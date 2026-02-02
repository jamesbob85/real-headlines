<script lang="ts">
	import type { ArticleWithState } from '$lib/supabase';

	interface Props {
		article: ArticleWithState;
		isSelected: boolean;
		onSelect: () => void;
		onToggleStar: () => void;
	}

	let { article, isSelected, onSelect, onToggleStar }: Props = $props();

	const hasRewrite = $derived(article.rewritten_title && article.rewritten_title !== article.original_title);
	const displayTitle = $derived(article.rewritten_title || article.original_title);

	function handleStarClick(e: MouseEvent) {
		e.stopPropagation();
		onToggleStar();
	}

	function formatDate(dateStr: string | null): string {
		if (!dateStr) return '';
		const date = new Date(dateStr);
		const now = new Date();
		const diffMs = now.getTime() - date.getTime();
		const diffMins = Math.floor(diffMs / 60000);
		const diffHours = Math.floor(diffMs / 3600000);
		const diffDays = Math.floor(diffMs / 86400000);

		if (diffMins < 60) return `${diffMins}m ago`;
		if (diffHours < 24) return `${diffHours}h ago`;
		if (diffDays < 7) return `${diffDays}d ago`;
		return date.toLocaleDateString();
	}
</script>

<div
	onclick={onSelect}
	onkeydown={(e) => e.key === 'Enter' && onSelect()}
	role="button"
	tabindex="0"
	class="w-full p-4 text-left border-b border-[var(--color-border)] hover:bg-[var(--color-bg)] transition-colors cursor-pointer {isSelected ? 'bg-[var(--color-primary)]/10' : ''} {article.is_read ? 'opacity-60' : ''}"
>
	<div class="flex items-start gap-3">
		<div class="flex-1 min-w-0">
			<div class="flex items-center gap-2 mb-1">
				{#if hasRewrite}
					<span
						data-testid="clarified-indicator"
						class="flex-shrink-0 w-4 h-4 flex items-center justify-center rounded-full bg-[var(--color-success)]/10 text-[var(--color-success)]"
						title="Headline clarified"
					>
						<svg class="w-2.5 h-2.5" fill="currentColor" viewBox="0 0 20 20">
							<path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
						</svg>
					</span>
				{/if}
				{#if article.feed_title}
					<span class="text-xs text-[var(--color-text-secondary)] truncate">
						{article.feed_title}
					</span>
				{/if}
			</div>
			<h3 class="text-sm font-medium text-[var(--color-text)] leading-snug mb-1 {article.is_read ? '' : 'font-semibold'}">
				{displayTitle}
			</h3>
			{#if hasRewrite}
				<p class="text-xs text-[var(--color-text-secondary)]/60 line-through leading-snug mb-1">
					{article.original_title}
				</p>
			{/if}
			<div class="flex items-center gap-2 text-xs text-[var(--color-text-secondary)]">
				{#if article.author}
					<span class="truncate max-w-[120px]">{article.author}</span>
					<span>·</span>
				{/if}
				<span>{formatDate(article.published_at)}</span>
			</div>
		</div>
		<div class="flex flex-col items-center gap-1 flex-shrink-0">
			<button
				data-testid="star-button"
				onclick={handleStarClick}
				class="p-1 rounded hover:bg-[var(--color-bg)] text-[var(--color-text-secondary)] hover:text-[var(--color-warning)] transition-colors"
				title={article.is_starred ? 'Unstar article' : 'Star article'}
			>
				{#if article.is_starred}
					<svg data-starred="true" class="w-4 h-4 text-[var(--color-warning)]" fill="currentColor" viewBox="0 0 20 20">
						<path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"></path>
					</svg>
				{:else}
					<svg data-starred="false" class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
						<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11.049 2.927c.3-.921 1.603-.921 1.902 0l1.519 4.674a1 1 0 00.95.69h4.915c.969 0 1.371 1.24.588 1.81l-3.976 2.888a1 1 0 00-.363 1.118l1.518 4.674c.3.922-.755 1.688-1.538 1.118l-3.976-2.888a1 1 0 00-1.176 0l-3.976 2.888c-.783.57-1.838-.197-1.538-1.118l1.518-4.674a1 1 0 00-.363-1.118l-3.976-2.888c-.784-.57-.38-1.81.588-1.81h4.914a1 1 0 00.951-.69l1.519-4.674z"></path>
					</svg>
				{/if}
			</button>
			{#if !article.is_read}
				<div class="w-2 h-2 rounded-full bg-[var(--color-primary)]"></div>
			{/if}
		</div>
	</div>
</div>
