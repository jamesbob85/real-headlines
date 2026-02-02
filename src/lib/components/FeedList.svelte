<script lang="ts">
	import type { FeedWithUnreadCount } from '$lib/supabase';

	interface Props {
		feeds: FeedWithUnreadCount[];
		selectedFeedId: string | null;
		onSelectFeed: (feedId: string | null) => void;
		onAddFeed: () => void;
		onDiscover?: () => void;
	}

	let { feeds, selectedFeedId, onSelectFeed, onAddFeed, onDiscover }: Props = $props();

	const totalUnread = $derived(feeds.reduce((sum, f) => sum + f.unread_count, 0));
</script>

<div class="h-full flex flex-col bg-[var(--color-bg-secondary)]">
	<!-- Header -->
	<div class="flex-shrink-0 p-4 border-b border-[var(--color-border)]">
		<div class="flex items-center justify-between">
			<h1 class="text-lg font-bold text-[var(--color-text)]">Feeds</h1>
			<div class="flex items-center gap-1">
				{#if onDiscover}
					<button
						onclick={onDiscover}
						class="p-2 rounded-lg hover:bg-[var(--color-bg)] text-[var(--color-text-secondary)] hover:text-[var(--color-text)] transition-colors"
						title="Discover feeds"
					>
						<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
							<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path>
						</svg>
					</button>
				{/if}
				<button
					onclick={onAddFeed}
					class="p-2 rounded-lg hover:bg-[var(--color-bg)] text-[var(--color-text-secondary)] hover:text-[var(--color-text)] transition-colors"
					title="Add feed"
				>
					<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
						<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"></path>
					</svg>
				</button>
			</div>
		</div>
	</div>

	<!-- Feed list -->
	<div class="flex-1 overflow-y-auto">
		<!-- All feeds option -->
		<button
			onclick={() => onSelectFeed(null)}
			class="w-full px-4 py-3 flex items-center justify-between text-left hover:bg-[var(--color-bg)] transition-colors {selectedFeedId === null ? 'bg-[var(--color-primary)]/10 border-r-2 border-[var(--color-primary)]' : ''}"
		>
			<div class="flex items-center gap-3">
				<div class="w-8 h-8 rounded-lg bg-[var(--color-primary)]/10 flex items-center justify-center">
					<svg class="w-4 h-4 text-[var(--color-primary)]" fill="none" stroke="currentColor" viewBox="0 0 24 24">
						<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 20H5a2 2 0 01-2-2V6a2 2 0 012-2h10a2 2 0 012 2v1m2 13a2 2 0 01-2-2V7m2 13a2 2 0 002-2V9a2 2 0 00-2-2h-2m-4-3H9M7 16h6M7 8h6v4H7V8z"></path>
					</svg>
				</div>
				<span class="font-medium text-[var(--color-text)]">All Articles</span>
			</div>
			{#if totalUnread > 0}
				<span class="px-2 py-0.5 text-xs font-medium rounded-full bg-[var(--color-primary)] text-white">
					{totalUnread}
				</span>
			{/if}
		</button>

		<!-- Individual feeds -->
		{#each feeds as feed (feed.id)}
			<button
				onclick={() => onSelectFeed(feed.id)}
				class="w-full px-4 py-3 flex items-center justify-between text-left hover:bg-[var(--color-bg)] transition-colors {selectedFeedId === feed.id ? 'bg-[var(--color-primary)]/10 border-r-2 border-[var(--color-primary)]' : ''}"
			>
				<div class="flex items-center gap-3 min-w-0">
					<div class="w-8 h-8 rounded-lg bg-[var(--color-border)] flex items-center justify-center flex-shrink-0">
						<span class="text-sm font-medium text-[var(--color-text-secondary)]">
							{(feed.title || feed.url)[0].toUpperCase()}
						</span>
					</div>
					<span class="font-medium text-[var(--color-text)] truncate">
						{feed.title || new URL(feed.url).hostname}
					</span>
				</div>
				{#if feed.unread_count > 0}
					<span class="px-2 py-0.5 text-xs font-medium rounded-full bg-[var(--color-text-secondary)]/20 text-[var(--color-text-secondary)] flex-shrink-0">
						{feed.unread_count}
					</span>
				{/if}
			</button>
		{/each}

		{#if feeds.length === 0}
			<div class="p-8 text-center">
				<div class="w-16 h-16 mx-auto mb-4 rounded-full bg-[var(--color-border)] flex items-center justify-center">
					<svg class="w-8 h-8 text-[var(--color-text-secondary)]" fill="none" stroke="currentColor" viewBox="0 0 24 24">
						<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 5c7.18 0 13 5.82 13 13M6 11a7 7 0 017 7m-6 0a1 1 0 110-2 1 1 0 010 2z"></path>
					</svg>
				</div>
				<p class="text-[var(--color-text-secondary)] mb-4">No feeds yet</p>
				<button
					onclick={onAddFeed}
					class="text-[var(--color-primary)] hover:underline font-medium"
				>
					Add your first feed
				</button>
			</div>
		{/if}
	</div>
</div>
