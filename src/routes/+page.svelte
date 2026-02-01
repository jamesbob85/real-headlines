<script lang="ts">
	import { goto } from '$app/navigation';
	import { auth } from '$lib/stores/auth';
	import { supabase, type Feed, type Article, type FeedWithUnreadCount, type ArticleWithState } from '$lib/supabase';
	import FeedList from '$lib/components/FeedList.svelte';
	import ArticleList from '$lib/components/ArticleList.svelte';
	import ReadingView from '$lib/components/ReadingView.svelte';
	import AddFeedModal from '$lib/components/AddFeedModal.svelte';

	// Mobile view state
	type MobileView = 'feeds' | 'articles' | 'reading';
	let mobileView = $state<MobileView>('feeds');

	// Data state
	let feeds = $state<FeedWithUnreadCount[]>([]);
	let articles = $state<ArticleWithState[]>([]);
	let selectedFeedId = $state<string | null>(null);
	let selectedArticle = $state<ArticleWithState | null>(null);
	let loadingArticles = $state(false);
	let showAddFeedModal = $state(false);

	// Derived state
	const selectedFeed = $derived(feeds.find(f => f.id === selectedFeedId));
	const feedTitle = $derived(selectedFeed?.title || selectedFeed?.url || 'All Articles');

	// Load feeds when user is authenticated
	$effect(() => {
		if ($auth.user && !$auth.loading) {
			loadFeeds();
		}
	});

	// Redirect to login if not authenticated
	$effect(() => {
		if (!$auth.loading && !$auth.user) {
			goto('/auth/login');
		}
	});

	async function loadFeeds() {
		const { data, error } = await supabase
			.from('feeds')
			.select('*')
			.order('title', { ascending: true });

		if (error) {
			console.error('Error loading feeds:', error);
			return;
		}

		// Get unread counts
		const feedsWithCounts: FeedWithUnreadCount[] = await Promise.all(
			(data || []).map(async (feed) => {
				const { count } = await supabase
					.from('articles')
					.select('id', { count: 'exact', head: true })
					.eq('feed_id', feed.id)
					.not('id', 'in',
						supabase
							.from('user_article_states')
							.select('article_id')
							.eq('user_id', $auth.user!.id)
							.eq('is_read', true)
					);

				return {
					...feed,
					unread_count: count || 0
				};
			})
		);

		feeds = feedsWithCounts;

		// Load articles for selected feed or all
		await loadArticles();
	}

	async function loadArticles() {
		loadingArticles = true;

		let query = supabase
			.from('articles')
			.select(`
				*,
				feeds!inner(title, user_id)
			`)
			.order('published_at', { ascending: false })
			.limit(100);

		if (selectedFeedId) {
			query = query.eq('feed_id', selectedFeedId);
		}

		const { data, error } = await query;

		if (error) {
			console.error('Error loading articles:', error);
			loadingArticles = false;
			return;
		}

		// Get read states
		const { data: readStates } = await supabase
			.from('user_article_states')
			.select('article_id, is_read')
			.eq('user_id', $auth.user!.id)
			.eq('is_read', true);

		const readArticleIds = new Set(readStates?.map(s => s.article_id) || []);

		articles = (data || []).map(article => ({
			...article,
			is_read: readArticleIds.has(article.id),
			feed_title: (article.feeds as any)?.title
		}));

		loadingArticles = false;
	}

	function handleSelectFeed(feedId: string | null) {
		selectedFeedId = feedId;
		selectedArticle = null;
		loadArticles();
		mobileView = 'articles';
	}

	async function handleSelectArticle(article: ArticleWithState) {
		selectedArticle = article;
		mobileView = 'reading';

		// Mark as read
		if (!article.is_read) {
			await supabase
				.from('user_article_states')
				.upsert({
					user_id: $auth.user!.id,
					article_id: article.id,
					is_read: true,
					read_at: new Date().toISOString()
				});

			// Update local state
			articles = articles.map(a =>
				a.id === article.id ? { ...a, is_read: true } : a
			);
			selectedArticle = { ...article, is_read: true };

			// Update unread counts
			feeds = feeds.map(f =>
				f.id === article.feed_id
					? { ...f, unread_count: Math.max(0, f.unread_count - 1) }
					: f
			);
		}
	}

	async function handleMarkUnread() {
		if (!selectedArticle) return;

		await supabase
			.from('user_article_states')
			.upsert({
				user_id: $auth.user!.id,
				article_id: selectedArticle.id,
				is_read: false,
				read_at: null
			});

		// Update local state
		articles = articles.map(a =>
			a.id === selectedArticle!.id ? { ...a, is_read: false } : a
		);
		selectedArticle = { ...selectedArticle, is_read: false };

		// Update unread counts
		feeds = feeds.map(f =>
			f.id === selectedArticle!.feed_id
				? { ...f, unread_count: f.unread_count + 1 }
				: f
		);
	}

	async function handleAddFeed(url: string) {
		// Get fresh session token
		const { data: { session } } = await supabase.auth.getSession();
		if (!session?.access_token) {
			throw new Error('Not authenticated. Please sign in again.');
		}

		// Call Edge Function to fetch and parse feed
		const response = await fetch(`https://fknsifjvinyccdvadisx.supabase.co/functions/v1/fetch-feed`, {
			method: 'POST',
			headers: {
				'Content-Type': 'application/json',
				'Authorization': `Bearer ${session.access_token}`
			},
			body: JSON.stringify({ url })
		});

		if (!response.ok) {
			const error = await response.json();
			throw new Error(error.message || 'Failed to add feed');
		}

		// Reload feeds
		await loadFeeds();
	}

	async function handleRefresh() {
		if (selectedFeedId) {
			// Refresh specific feed
			const feed = feeds.find(f => f.id === selectedFeedId);
			if (feed) {
				loadingArticles = true;
				try {
					const { data: { session } } = await supabase.auth.getSession();
					if (session?.access_token) {
						await fetch(`https://fknsifjvinyccdvadisx.supabase.co/functions/v1/fetch-feed`, {
							method: 'POST',
							headers: {
								'Content-Type': 'application/json',
								'Authorization': `Bearer ${session.access_token}`
							},
							body: JSON.stringify({ url: feed.url, feedId: feed.id })
						});
					}
				} catch (e) {
					console.error('Error refreshing feed:', e);
				}
			}
		}
		await loadArticles();
	}

	function handleBackToFeeds() {
		mobileView = 'feeds';
		selectedArticle = null;
	}

	function handleBackToArticles() {
		mobileView = 'articles';
		selectedArticle = null;
	}

	async function handleSignOut() {
		await auth.signOut();
		goto('/auth/login');
	}
</script>

{#if $auth.loading}
	<div class="min-h-screen flex items-center justify-center bg-[var(--color-bg)]">
		<svg class="animate-spin h-8 w-8 text-[var(--color-primary)]" viewBox="0 0 24 24">
			<circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4" fill="none"></circle>
			<path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
		</svg>
	</div>
{:else if $auth.user}
	<div class="h-screen flex flex-col bg-[var(--color-bg)]">
		<!-- Top bar (mobile only) -->
		<div class="md:hidden flex-shrink-0 h-14 border-b border-[var(--color-border)] bg-[var(--color-bg-secondary)] flex items-center justify-between px-4">
			<h1 class="font-bold text-[var(--color-text)]">Real Headlines</h1>
			<button
				onclick={handleSignOut}
				class="p-2 rounded-lg hover:bg-[var(--color-bg)] text-[var(--color-text-secondary)] hover:text-[var(--color-text)] transition-colors"
				title="Sign out"
			>
				<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
					<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"></path>
				</svg>
			</button>
		</div>

		<!-- Main content -->
		<div class="flex-1 flex overflow-hidden">
			<!-- Desktop: Three-panel layout -->
			<!-- Mobile: Single panel based on mobileView -->

			<!-- Feed list panel -->
			<div class="hidden md:block w-64 flex-shrink-0 border-r border-[var(--color-border)]">
				<div class="h-full flex flex-col">
					<div class="flex-1 overflow-hidden">
						<FeedList
							{feeds}
							{selectedFeedId}
							onSelectFeed={handleSelectFeed}
							onAddFeed={() => showAddFeedModal = true}
						/>
					</div>
					<div class="flex-shrink-0 p-4 border-t border-[var(--color-border)] bg-[var(--color-bg-secondary)]">
						<button
							onclick={handleSignOut}
							class="w-full flex items-center gap-2 px-3 py-2 rounded-lg text-sm text-[var(--color-text-secondary)] hover:bg-[var(--color-bg)] hover:text-[var(--color-text)] transition-colors"
						>
							<svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
								<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"></path>
							</svg>
							Sign out
						</button>
					</div>
				</div>
			</div>

			<!-- Article list panel -->
			<div class="hidden md:block w-80 flex-shrink-0 border-r border-[var(--color-border)]">
				<ArticleList
					{articles}
					selectedArticleId={selectedArticle?.id ?? null}
					onSelectArticle={handleSelectArticle}
					{feedTitle}
					loading={loadingArticles}
					onRefresh={handleRefresh}
				/>
			</div>

			<!-- Reading view panel -->
			<div class="hidden md:block flex-1">
				<ReadingView
					article={selectedArticle}
					onMarkUnread={handleMarkUnread}
				/>
			</div>

			<!-- Mobile views -->
			<div class="md:hidden flex-1">
				{#if mobileView === 'feeds'}
					<FeedList
						{feeds}
						{selectedFeedId}
						onSelectFeed={handleSelectFeed}
						onAddFeed={() => showAddFeedModal = true}
					/>
				{:else if mobileView === 'articles'}
					<ArticleList
						{articles}
						selectedArticleId={selectedArticle?.id ?? null}
						onSelectArticle={handleSelectArticle}
						{feedTitle}
						loading={loadingArticles}
						onRefresh={handleRefresh}
						onBack={handleBackToFeeds}
						showBack={true}
					/>
				{:else}
					<ReadingView
						article={selectedArticle}
						onBack={handleBackToArticles}
						showBack={true}
						onMarkUnread={handleMarkUnread}
					/>
				{/if}
			</div>
		</div>
	</div>

	<AddFeedModal
		open={showAddFeedModal}
		onClose={() => showAddFeedModal = false}
		onAdd={handleAddFeed}
	/>
{/if}
