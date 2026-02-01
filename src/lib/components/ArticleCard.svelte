<script lang="ts">
	import type { ArticleWithState } from '$lib/supabase';

	interface Props {
		article: ArticleWithState;
		isSelected: boolean;
		onSelect: () => void;
		showOriginal?: boolean;
	}

	let { article, isSelected, onSelect, showOriginal = false }: Props = $props();

	let showingOriginal = $state(false);

	const displayTitle = $derived(
		showingOriginal || showOriginal
			? article.original_title
			: (article.rewritten_title || article.original_title)
	);

	const hasRewrite = $derived(article.rewritten_title && article.rewritten_title !== article.original_title);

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

	function toggleOriginal(e: MouseEvent) {
		e.stopPropagation();
		showingOriginal = !showingOriginal;
	}
</script>

<button
	onclick={onSelect}
	class="w-full p-4 text-left border-b border-[var(--color-border)] hover:bg-[var(--color-bg)] transition-colors {isSelected ? 'bg-[var(--color-primary)]/10' : ''} {article.is_read ? 'opacity-60' : ''}"
>
	<div class="flex items-start gap-3">
		<div class="flex-1 min-w-0">
			<div class="flex items-center gap-2 mb-1">
				{#if hasRewrite}
					<span
						role="button"
						tabindex="0"
						onclick={toggleOriginal}
						onkeydown={(e) => e.key === 'Enter' && toggleOriginal(e as any)}
						class="flex-shrink-0 px-1.5 py-0.5 text-[10px] font-medium rounded bg-[var(--color-success)]/10 text-[var(--color-success)] hover:bg-[var(--color-success)]/20 transition-colors cursor-pointer"
						title={showingOriginal ? 'Show clarified headline' : 'Show original headline'}
					>
						{showingOriginal ? 'Original' : 'Clarified'}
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
			<div class="flex items-center gap-2 text-xs text-[var(--color-text-secondary)]">
				{#if article.author}
					<span class="truncate max-w-[120px]">{article.author}</span>
					<span>·</span>
				{/if}
				<span>{formatDate(article.published_at)}</span>
			</div>
		</div>
		{#if !article.is_read}
			<div class="w-2 h-2 rounded-full bg-[var(--color-primary)] flex-shrink-0 mt-1.5"></div>
		{/if}
	</div>
</button>
