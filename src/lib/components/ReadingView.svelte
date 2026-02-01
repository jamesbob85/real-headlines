<script lang="ts">
	import type { ArticleWithState } from '$lib/supabase';

	interface Props {
		article: ArticleWithState | null;
		onBack?: () => void;
		showBack?: boolean;
		onMarkUnread?: () => void;
	}

	let { article, onBack, showBack = false, onMarkUnread }: Props = $props();

	let showingOriginal = $state(false);

	const hasRewrite = $derived(
		article?.rewritten_title && article.rewritten_title !== article.original_title
	);

	const displayTitle = $derived(
		article
			? (showingOriginal ? article.original_title : (article.rewritten_title || article.original_title))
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
						<button
							onclick={() => showingOriginal = !showingOriginal}
							class="inline-flex items-center gap-1.5 px-2 py-1 mb-3 text-xs font-medium rounded-full bg-[var(--color-success)]/10 text-[var(--color-success)] hover:bg-[var(--color-success)]/20 transition-colors"
						>
							<svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
								<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 10V3L4 14h7v7l9-11h-7z"></path>
							</svg>
							{showingOriginal ? 'Showing original' : 'Clarified headline'}
						</button>
					{/if}
					<h1 class="text-2xl md:text-3xl font-bold text-[var(--color-text)] leading-tight mb-4">
						{displayTitle}
					</h1>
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
