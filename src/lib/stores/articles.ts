import { writable, get } from 'svelte/store';
import { supabase, type ArticleWithState } from '$lib/supabase';
import { auth } from './auth';
import { feeds } from './feeds';
import {
	db,
	cacheArticle,
	getCachedArticles,
	updateReadState as updateLocalReadState,
	getPendingSync,
	clearPendingSync,
	isOnline,
	type CachedArticle
} from '$lib/db';

function createArticlesStore() {
	const { subscribe, set, update } = writable<ArticleWithState[]>([]);
	const loading = writable(false);

	return {
		subscribe,
		loading,

		async load(feedId?: string | null) {
			const authState = get(auth);
			if (!authState.user) return;

			loading.set(true);

			// Try to load from network first
			if (isOnline()) {
				try {
					let query = supabase
						.from('articles')
						.select(`
							*,
							feeds!inner(title, user_id)
						`)
						.order('published_at', { ascending: false })
						.limit(100);

					if (feedId) {
						query = query.eq('feed_id', feedId);
					}

					const { data, error } = await query;

					if (error) throw error;

					// Get read states
					const { data: readStates } = await supabase
						.from('user_article_states')
						.select('article_id, is_read')
						.eq('user_id', authState.user.id)
						.eq('is_read', true);

					const readArticleIds = new Set(readStates?.map(s => s.article_id) || []);

					const articles: ArticleWithState[] = (data || []).map(article => ({
						...article,
						is_read: readArticleIds.has(article.id),
						feed_title: (article.feeds as any)?.title
					}));

					set(articles);

					// Cache articles for offline use
					for (const article of articles) {
						await cacheArticle({
							id: article.id,
							feed_id: article.feed_id,
							feed_title: article.feed_title || '',
							guid: article.guid,
							original_title: article.original_title,
							rewritten_title: article.rewritten_title,
							link: article.link,
							content: article.content,
							summary: article.summary,
							author: article.author,
							published_at: article.published_at,
							cached_at: new Date().toISOString(),
							is_read: article.is_read
						});
					}

					loading.set(false);
					return;
				} catch (error) {
					console.error('Error loading articles from network:', error);
				}
			}

			// Fall back to cached articles
			try {
				const cached = await getCachedArticles(feedId || undefined);
				const articles: ArticleWithState[] = cached.map(a => ({
					id: a.id,
					feed_id: a.feed_id,
					guid: a.guid,
					original_title: a.original_title,
					rewritten_title: a.rewritten_title,
					link: a.link,
					content: a.content,
					summary: a.summary,
					author: a.author,
					published_at: a.published_at,
					created_at: a.cached_at,
					is_read: a.is_read,
					feed_title: a.feed_title
				}));
				set(articles);
			} catch (error) {
				console.error('Error loading cached articles:', error);
				set([]);
			}

			loading.set(false);
		},

		async markAsRead(articleId: string, feedId: string) {
			const authState = get(auth);
			if (!authState.user) return;

			// Update local state immediately
			update(articles => articles.map(a =>
				a.id === articleId ? { ...a, is_read: true } : a
			));

			// Update feeds unread count
			feeds.updateUnreadCount(feedId, -1);

			// Update local cache
			await updateLocalReadState(articleId, true);

			// Sync to server if online
			if (isOnline()) {
				try {
					await supabase
						.from('user_article_states')
						.upsert({
							user_id: authState.user.id,
							article_id: articleId,
							is_read: true,
							read_at: new Date().toISOString()
						});
				} catch (error) {
					console.error('Error syncing read state:', error);
				}
			}
		},

		async markAsUnread(articleId: string, feedId: string) {
			const authState = get(auth);
			if (!authState.user) return;

			// Update local state immediately
			update(articles => articles.map(a =>
				a.id === articleId ? { ...a, is_read: false } : a
			));

			// Update feeds unread count
			feeds.updateUnreadCount(feedId, 1);

			// Update local cache
			await updateLocalReadState(articleId, false);

			// Sync to server if online
			if (isOnline()) {
				try {
					await supabase
						.from('user_article_states')
						.upsert({
							user_id: authState.user.id,
							article_id: articleId,
							is_read: false,
							read_at: null
						});
				} catch (error) {
					console.error('Error syncing read state:', error);
				}
			}
		},

		async syncPending() {
			const authState = get(auth);
			if (!authState.user || !isOnline()) return;

			const pending = await getPendingSync();
			if (pending.length === 0) return;

			const syncedIds: number[] = [];

			for (const item of pending) {
				try {
					await supabase
						.from('user_article_states')
						.upsert({
							user_id: authState.user.id,
							article_id: item.article_id,
							is_read: item.is_read,
							read_at: item.is_read ? item.timestamp : null
						});
					if (item.id) syncedIds.push(item.id);
				} catch (error) {
					console.error('Error syncing pending state:', error);
				}
			}

			if (syncedIds.length > 0) {
				await clearPendingSync(syncedIds);
			}
		}
	};
}

export const articles = createArticlesStore();
