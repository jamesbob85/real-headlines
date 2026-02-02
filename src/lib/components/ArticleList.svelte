<script lang="ts">
	import type { ArticleWithState } from '$lib/supabase';
	import ArticleCard from './ArticleCard.svelte';

	interface Props {
		articles: ArticleWithState[];
		selectedArticleId: string | null;
		onSelectArticle: (article: ArticleWithState) => void;
		onToggleStar: (article: ArticleWithState) => void;
		feedTitle: string;
		loading: boolean;
		onRefresh: () => void;
		onBack?: () => void;
		showBack?: boolean;
	}

	let {
		articles,
		selectedArticleId,
		onSelectArticle,
		onToggleStar,
		feedTitle,
		loading,
		onRefresh,
		onBack,
		showBack = false
	}: Props = $props();
</script>

<div class="h-full flex flex-col bg-[var(--color-bg-secondary)]">
	<!-- Header -->
	<div class="flex-shrink-0 p-4 border-b border-[var(--color-border)]">
		<div class="flex items-center justify-between gap-3">
			<div class="flex items-center gap-3 min-w-0">
				{#if showBack}
					<button
						onclick={onBack}
						aria-label="Back to feeds"
						class="p-2 -ml-2 rounded-lg hover:bg-[var(--color-bg)] text-[var(--color-text-secondary)] hover:text-[var(--color-text)] transition-colors"
					>
						<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
							<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7"></path>
						</svg>
					</button>
				{/if}
				<h2 class="text-lg font-bold text-[var(--color-text)] truncate">{feedTitle}</h2>
			</div>
			<button
				onclick={onRefresh}
				disabled={loading}
				class="p-2 rounded-lg hover:bg-[var(--color-bg)] text-[var(--color-text-secondary)] hover:text-[var(--color-text)] transition-colors disabled:opacity-50"
				title="Refresh"
			>
				<svg class="w-5 h-5 {loading ? 'animate-spin' : ''}" fill="none" stroke="currentColor" viewBox="0 0 24 24">
					<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
				</svg>
			</button>
		</div>
	</div>

	<!-- Article list -->
	<div class="flex-1 overflow-y-auto">
		{#if loading && articles.length === 0}
			<div class="p-8 text-center">
				<svg class="animate-spin h-8 w-8 mx-auto text-[var(--color-primary)]" viewBox="0 0 24 24">
					<circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4" fill="none"></circle>
					<path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
				</svg>
				<p class="mt-4 text-[var(--color-text-secondary)]">Loading articles...</p>
			</div>
		{:else if articles.length === 0}
			<div class="p-8 text-center">
				<div class="w-16 h-16 mx-auto mb-4 rounded-full bg-[var(--color-border)] flex items-center justify-center">
					<svg class="w-8 h-8 text-[var(--color-text-secondary)]" fill="none" stroke="currentColor" viewBox="0 0 24 24">
						<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
					</svg>
				</div>
				<p class="text-[var(--color-text-secondary)]">No articles yet</p>
			</div>
		{:else}
			{#each articles as article (article.id)}
				<ArticleCard
					{article}
					isSelected={selectedArticleId === article.id}
					onSelect={() => onSelectArticle(article)}
					onToggleStar={() => onToggleStar(article)}
				/>
			{/each}
		{/if}
	</div>
</div>
