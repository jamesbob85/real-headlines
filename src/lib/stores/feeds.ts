import { writable, derived, get } from 'svelte/store';
import { supabase, type Feed, type FeedWithUnreadCount } from '$lib/supabase';
import { auth } from './auth';

function createFeedsStore() {
	const { subscribe, set, update } = writable<FeedWithUnreadCount[]>([]);

	return {
		subscribe,

		async load() {
			const authState = get(auth);
			if (!authState.user) return;

			const { data, error } = await supabase
				.from('feeds')
				.select('*')
				.order('title', { ascending: true });

			if (error) {
				console.error('Error loading feeds:', error);
				return;
			}

			// Get unread counts for each feed
			const feedsWithCounts: FeedWithUnreadCount[] = await Promise.all(
				(data || []).map(async (feed) => {
					const { count } = await supabase
						.from('articles')
						.select('id', { count: 'exact', head: true })
						.eq('feed_id', feed.id);

					const { count: readCount } = await supabase
						.from('user_article_states')
						.select('article_id', { count: 'exact', head: true })
						.eq('user_id', authState.user!.id)
						.eq('is_read', true)
						.in('article_id',
							(await supabase
								.from('articles')
								.select('id')
								.eq('feed_id', feed.id)
							).data?.map(a => a.id) || []
						);

					return {
						...feed,
						unread_count: (count || 0) - (readCount || 0)
					};
				})
			);

			set(feedsWithCounts);
		},

		async add(url: string) {
			const authState = get(auth);
			if (!authState.session) throw new Error('Not authenticated');

			const response = await fetch(
				`https://fknsifjvinyccdvadisx.supabase.co/functions/v1/fetch-feed`,
				{
					method: 'POST',
					headers: {
						'Content-Type': 'application/json',
						'Authorization': `Bearer ${authState.session.access_token}`
					},
					body: JSON.stringify({ url })
				}
			);

			if (!response.ok) {
				const error = await response.json();
				throw new Error(error.message || 'Failed to add feed');
			}

			// Reload feeds
			await this.load();
		},

		async delete(feedId: string) {
			const { error } = await supabase
				.from('feeds')
				.delete()
				.eq('id', feedId);

			if (error) throw error;

			update(feeds => feeds.filter(f => f.id !== feedId));
		},

		updateUnreadCount(feedId: string, delta: number) {
			update(feeds => feeds.map(f =>
				f.id === feedId
					? { ...f, unread_count: Math.max(0, f.unread_count + delta) }
					: f
			));
		}
	};
}

export const feeds = createFeedsStore();
