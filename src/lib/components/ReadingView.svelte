<script lang="ts">
	import type { ArticleWithState } from '$lib/supabase';

	interface Props {
		article: ArticleWithState | null;
		onBack?: () => void;
		showBack?: boolean;
		onMarkUnread?: () => void;
		onToggleStar?: (article: ArticleWithState) => void;
	}

	let { article, onBack, showBack = false, onMarkUnread, onToggleStar }: Props = $props();

	const hasRewrite = $derived(
		article?.rewritten_title && article.rewritten_title !== article.original_title
	);

	const displayTitle = $derived(
		article
			? (article.rewritten_title || article.original_title)
			: ''
	);

	function formatDate(dateStr: string | null): string {
		if (!dateStr) return '';
		return new Date(dateStr).toLocaleDateString('en-US', {
			weekday: 'long',
			year: 'numeric',
			month: 'long',
			day: 'numeric'
		});
	}
</script>

<div class="h-full flex flex-col bg-[var(--color-bg)]">
	{#if article}
		<!-- Header -->
		<div class="flex-shrink-0 p-4 border-b border-[var(--color-border)] bg-[var(--color-bg-secondary)]">
			<div class="flex items-center justify-between gap-3">
				<div class="flex items-center gap-2">
					{#if showBack}
						<button
							onclick={onBack}
							aria-label="Back to articles"
							class="p-2 -ml-2 rounded-lg hover:bg-[var(--color-bg)] text-[var(--color-text-secondary)] hover:text-[var(--color-text)] transition-colors"
						>
							<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
								<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7"></path>
							</svg>
						</button>
					{/if}
				</div>
				<div class="flex items-center gap-2">
					{#if onToggleStar}
						<button
							data-testid="star-button-reading"
							onclick={() => onToggleStar(article)}
							class="p-2 rounded-lg hover:bg-[var(--color-bg)] text-[var(--color-text-secondary)] hover:text-[var(--color-warning)] transition-colors"
							title={article.is_starred ? 'Unstar article' : 'Star article'}
						>
							{#if article.is_starred}
								<svg data-starred="true" class="w-5 h-5 text-[var(--color-warning)]" fill="currentColor" viewBox="0 0 20 20">
									<path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"></path>
								</svg>
							{:else}
								<svg data-starred="false" class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
									<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11.049 2.927c.3-.921 1.603-.921 1.902 0l1.519 4.674a1 1 0 00.95.69h4.915c.969 0 1.371 1.24.588 1.81l-3.976 2.888a1 1 0 00-.363 1.118l1.518 4.674c.3.922-.755 1.688-1.538 1.118l-3.976-2.888a1 1 0 00-1.176 0l-3.976 2.888c-.783.57-1.838-.197-1.538-1.118l1.518-4.674a1 1 0 00-.363-1.118l-3.976-2.888c-.784-.57-.38-1.81.588-1.81h4.914a1 1 0 00.951-.69l1.519-4.674z"></path>
								</svg>
							{/if}
						</button>
					{/if}
					{#if onMarkUnread}
						<button
							onclick={onMarkUnread}
							class="p-2 rounded-lg hover:bg-[var(--color-bg)] text-[var(--color-text-secondary)] hover:text-[var(--color-text)] transition-colors"
							title="Mark as unread"
						>
							<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
								<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 8l7.89 5.26a2 2 0 002.22 0L21 8M5 19h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z"></path>
							</svg>
						</button>
					{/if}
					<a
						href={article.link}
						target="_blank"
						rel="noopener noreferrer"
						class="p-2 rounded-lg hover:bg-[var(--color-bg)] text-[var(--color-text-secondary)] hover:text-[var(--color-text)] transition-colors"
						title="Open original"
					>
						<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
							<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 6H6a2 2 0 00-2 2v10a2 2 0 002 2h10a2 2 0 002-2v-4M14 4h6m0 0v6m0-6L10 14"></path>
						</svg>
					</a>
				</div>
			</div>
		</div>

		<!-- Content -->
		<div class="flex-1 overflow-y-auto">
			<article class="max-w-2xl mx-auto p-6">
				<!-- Title section -->
				<header class="mb-8">
					{#if hasRewrite}
						<span class="inline-flex items-center gap-1.5 px-2 py-1 mb-3 text-xs font-medium rounded-full bg-[var(--color-success)]/10 text-[var(--color-success)]">
							<svg class="w-3 h-3" fill="currentColor" viewBox="0 0 20 20">
								<path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
							</svg>
							Clarified
						</span>
					{/if}
					<h1 class="text-2xl md:text-3xl font-bold text-[var(--color-text)] leading-tight mb-4">
						{displayTitle}
					</h1>
					{#if hasRewrite}
						<div
							data-testid="original-headline-box"
							class="mb-4 p-3 rounded-lg border border-[var(--color-border)] bg-[var(--color-bg-secondary)]/50"
						>
							<span class="block text-xs text-[var(--color-text-secondary)] mb-1">Original headline:</span>
							<span class="text-sm text-[var(--color-text-secondary)] line-through">
								{article.original_title}
							</span>
						</div>
					{/if}
					<div class="flex flex-wrap items-center gap-x-3 gap-y-1 text-sm text-[var(--color-text-secondary)]">
						{#if article.author}
							<span>{article.author}</span>
							<span>·</span>
						{/if}
						{#if article.published_at}
							<time datetime={article.published_at}>{formatDate(article.published_at)}</time>
						{/if}
						{#if article.feed_title}
							<span>·</span>
							<span>{article.feed_title}</span>
						{/if}
					</div>
				</header>

				<!-- Summary -->
				{#if article.summary}
					<div class="mb-8 p-4 rounded-lg bg-[var(--color-bg-secondary)] border border-[var(--color-border)]">
						<p class="text-[var(--color-text-secondary)] italic">{article.summary}</p>
					</div>
				{/if}

				<!-- Content -->
				{#if article.content}
					<div class="prose prose-slate dark:prose-invert max-w-none">
						{@html article.content}
					</div>
				{:else}
					<div class="text-center py-12">
						<p class="text-[var(--color-text-secondary)] mb-4">Full content not available in feed.</p>
						<a
							href={article.link}
							target="_blank"
							rel="noopener noreferrer"
							class="inline-flex items-center gap-2 px-4 py-2 rounded-lg bg-[var(--color-primary)] text-white font-medium hover:bg-[var(--color-primary-hover)] transition-colors"
						>
							Read on website
							<svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
								<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 6H6a2 2 0 00-2 2v10a2 2 0 002 2h10a2 2 0 002-2v-4M14 4h6m0 0v6m0-6L10 14"></path>
							</svg>
						</a>
					</div>
				{/if}
			</article>
		</div>
	{:else}
		<!-- Empty state -->
		<div class="h-full flex items-center justify-center">
			<div class="text-center p-8">
				<div class="w-20 h-20 mx-auto mb-6 rounded-full bg-[var(--color-border)] flex items-center justify-center">
					<svg class="w-10 h-10 text-[var(--color-text-secondary)]" fill="none" stroke="currentColor" viewBox="0 0 24 24">
						<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.747 0 3.332.477 4.5 1.253v13C19.832 18.477 18.247 18 16.5 18c-1.746 0-3.332.477-4.5 1.253"></path>
					</svg>
				</div>
				<h2 class="text-xl font-semibold text-[var(--color-text)] mb-2">Select an article</h2>
				<p class="text-[var(--color-text-secondary)]">Choose an article from the list to start reading</p>
			</div>
		</div>
	{/if}
</div>
