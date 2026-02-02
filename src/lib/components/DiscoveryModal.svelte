<script lang="ts">
	import { supabase, type FeedCategory, type DiscoveryFeed } from '$lib/supabase';
	import { auth } from '$lib/stores/auth';
	import FeedDiscoveryCard from './FeedDiscoveryCard.svelte';
	import DiscoveryCategoryNav from './DiscoveryCategoryNav.svelte';
	import SubmitFeedModal from './SubmitFeedModal.svelte';

	type FilterType = 'popular' | 'new' | 'indie' | 'category';

	interface Props {
		open: boolean;
		onClose: () => void;
		onSubscribe: (url: string) => Promise<void>;
	}

	let { open, onClose, onSubscribe }: Props = $props();

	// State
	let categories = $state<FeedCategory[]>([]);
	let feeds = $state<DiscoveryFeed[]>([]);
	let loading = $state(false);
	let searchQuery = $state('');
	let selectedFilter = $state<FilterType>('popular');
	let selectedCategoryId = $state<string | null>(null);
	let showSubmitModal = $state(false);
	let subscribingFeedId = $state<string | null>(null);
	let searchTimeout: ReturnType<typeof setTimeout> | null = null;

	// Mobile tab state
	let showMobileNav = $state(false);

	// Load categories on mount
	$effect(() => {
		if (open) {
			loadCategories();
			loadFeeds();
		}
	});

	// Debounced search
	$effect(() => {
		if (searchTimeout) {
			clearTimeout(searchTimeout);
		}
		if (searchQuery !== undefined) {
			searchTimeout = setTimeout(() => {
				loadFeeds();
			}, 300);
		}
	});

	async function loadCategories() {
		const { data, error } = await supabase
			.from('feed_categories')
			.select('*')
			.order('display_order', { ascending: true });

		if (!error && data) {
			categories = data;
		}
	}

	async function loadFeeds() {
		loading = true;

		try {
			const { data: { session } } = await supabase.auth.getSession();

			// Build query parameters
			const params = new URLSearchParams();

			if (searchQuery) {
				params.set('search', searchQuery);
			}

			if (selectedFilter === 'popular') {
				params.set('sort', 'popular');
			} else if (selectedFilter === 'new') {
				params.set('sort', 'new');
			} else if (selectedFilter === 'indie') {
				params.set('indie', 'true');
			} else if (selectedFilter === 'category' && selectedCategoryId) {
				params.set('category', selectedCategoryId);
			}

			params.set('limit', '50');

			const response = await fetch(
				`https://fknsifjvinyccdvadisx.supabase.co/functions/v1/get-discovery-feeds?${params.toString()}`,
				{
					headers: {
						'Content-Type': 'application/json',
						...(session?.access_token ? { 'Authorization': `Bearer ${session.access_token}` } : {})
					}
				}
			);

			if (response.ok) {
				const data = await response.json();
				feeds = data.feeds || [];
			}
		} catch (error) {
			console.error('Error loading discovery feeds:', error);
		} finally {
			loading = false;
		}
	}

	function handleSelectFilter(filter: FilterType, categoryId?: string) {
		selectedFilter = filter;
		selectedCategoryId = categoryId || null;
		showMobileNav = false;
		loadFeeds();
	}

	async function handleSubscribe(feed: DiscoveryFeed) {
		if (feed.is_subscribed) return;

		subscribingFeedId = feed.id;

		try {
			await onSubscribe(feed.url);
			// Update local state to show subscribed
			feeds = feeds.map(f =>
				f.id === feed.id
					? { ...f, is_subscribed: true, subscriber_count: f.subscriber_count + 1 }
					: f
			);
		} catch (error) {
			console.error('Error subscribing to feed:', error);
		} finally {
			subscribingFeedId = null;
		}
	}

	function handleKeydown(e: KeyboardEvent) {
		if (e.key === 'Escape') {
			if (showSubmitModal) {
				showSubmitModal = false;
			} else {
				onClose();
			}
		}
	}

	function handleBackdropClick(e: MouseEvent) {
		if (e.target === e.currentTarget) {
			onClose();
		}
	}

	function getFilterTitle(): string {
		switch (selectedFilter) {
			case 'popular': return 'Popular Feeds';
			case 'new': return 'New Feeds';
			case 'indie': return 'Indie Blogs';
			case 'category': {
				const cat = categories.find(c => c.id === selectedCategoryId);
				return cat?.name || 'Feeds';
			}
			default: return 'Discover Feeds';
		}
	}
</script>

<svelte:window onkeydown={handleKeydown} />

{#if open}
	<!-- svelte-ignore a11y_click_events_have_key_events -->
	<div
		class="fixed inset-0 bg-black/50 backdrop-blur-sm z-50 flex items-center justify-center p-4"
		onclick={handleBackdropClick}
		role="dialog"
		aria-modal="true"
		aria-labelledby="discovery-title"
		tabindex="-1"
	>
		<!-- svelte-ignore a11y_click_events_have_key_events a11y_no_static_element_interactions -->
		<div
			class="bg-[var(--color-bg-secondary)] rounded-2xl shadow-xl border border-[var(--color-border)] w-full max-w-4xl max-h-[85vh] flex flex-col"
			onclick={(e) => e.stopPropagation()}
		>
			<!-- Header -->
			<div class="flex-shrink-0 p-4 border-b border-[var(--color-border)]">
				<div class="flex items-center justify-between gap-4">
					<!-- Mobile menu button -->
					<button
						onclick={() => showMobileNav = !showMobileNav}
						class="md:hidden p-2 -ml-2 rounded-lg hover:bg-[var(--color-bg)] text-[var(--color-text-secondary)]"
						aria-label="Toggle navigation"
					>
						<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
							<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16"></path>
						</svg>
					</button>

					<!-- Search -->
					<div class="flex-1 relative">
						<svg class="absolute left-3 top-1/2 -translate-y-1/2 w-5 h-5 text-[var(--color-text-secondary)]" fill="none" stroke="currentColor" viewBox="0 0 24 24">
							<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path>
						</svg>
						<input
							type="search"
							bind:value={searchQuery}
							placeholder="Search feeds..."
							class="w-full pl-10 pr-4 py-2 rounded-lg border border-[var(--color-border)] bg-[var(--color-bg)] text-[var(--color-text)] placeholder-[var(--color-text-secondary)] focus:outline-none focus:ring-2 focus:ring-[var(--color-primary)] focus:border-transparent"
						/>
					</div>

					<!-- Close button -->
					<button
						onclick={onClose}
						class="p-2 rounded-lg hover:bg-[var(--color-bg)] text-[var(--color-text-secondary)] hover:text-[var(--color-text)] transition-colors"
						aria-label="Close"
					>
						<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
							<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
						</svg>
					</button>
				</div>
			</div>

			<!-- Content -->
			<div class="flex-1 flex overflow-hidden">
				<!-- Sidebar (desktop) -->
				<div class="hidden md:block w-48 flex-shrink-0 border-r border-[var(--color-border)] p-3 overflow-y-auto">
					<DiscoveryCategoryNav
						{categories}
						{selectedFilter}
						{selectedCategoryId}
						onSelectFilter={handleSelectFilter}
					/>
				</div>

				<!-- Mobile nav overlay -->
				{#if showMobileNav}
					<div class="md:hidden absolute inset-0 z-10 bg-[var(--color-bg-secondary)] p-4 overflow-y-auto">
						<div class="flex items-center justify-between mb-4">
							<h3 class="font-semibold text-[var(--color-text)]">Categories</h3>
							<button
								onclick={() => showMobileNav = false}
								class="p-2 rounded-lg hover:bg-[var(--color-bg)] text-[var(--color-text-secondary)]"
								aria-label="Close navigation"
							>
								<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
									<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
								</svg>
							</button>
						</div>
						<DiscoveryCategoryNav
							{categories}
							{selectedFilter}
							{selectedCategoryId}
							onSelectFilter={handleSelectFilter}
						/>
					</div>
				{/if}

				<!-- Feed list -->
				<div class="flex-1 overflow-y-auto p-4">
					<h2 id="discovery-title" class="text-lg font-semibold text-[var(--color-text)] mb-4">
						{getFilterTitle()}
					</h2>

					{#if loading}
						<div class="flex items-center justify-center py-12">
							<svg class="animate-spin h-8 w-8 text-[var(--color-primary)]" viewBox="0 0 24 24">
								<circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4" fill="none"></circle>
								<path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
							</svg>
						</div>
					{:else if feeds.length === 0}
						<div class="text-center py-12">
							<div class="w-16 h-16 mx-auto mb-4 rounded-full bg-[var(--color-border)] flex items-center justify-center">
								<svg class="w-8 h-8 text-[var(--color-text-secondary)]" fill="none" stroke="currentColor" viewBox="0 0 24 24">
									<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 5c7.18 0 13 5.82 13 13M6 11a7 7 0 017 7m-6 0a1 1 0 110-2 1 1 0 010 2z"></path>
								</svg>
							</div>
							<p class="text-[var(--color-text-secondary)] mb-2">No feeds found</p>
							<p class="text-sm text-[var(--color-text-secondary)]">
								{searchQuery ? 'Try a different search term' : 'Be the first to add a feed!'}
							</p>
						</div>
					{:else}
						<div class="space-y-3">
							{#each feeds as feed (feed.id)}
								<FeedDiscoveryCard
									{feed}
									onSubscribe={handleSubscribe}
									subscribing={subscribingFeedId === feed.id}
								/>
							{/each}
						</div>
					{/if}
				</div>
			</div>

			<!-- Footer -->
			<div class="flex-shrink-0 p-4 border-t border-[var(--color-border)] flex items-center justify-between">
				<p class="text-sm text-[var(--color-text-secondary)]">
					Don't see your favorite feed?
				</p>
				<button
					onclick={() => showSubmitModal = true}
					class="text-sm font-medium text-[var(--color-primary)] hover:underline"
				>
					Submit a feed
				</button>
			</div>
		</div>
	</div>

	<SubmitFeedModal
		open={showSubmitModal}
		onClose={() => showSubmitModal = false}
	/>
{/if}
