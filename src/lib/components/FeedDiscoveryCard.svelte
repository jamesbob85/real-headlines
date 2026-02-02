<script lang="ts">
	import type { DiscoveryFeed } from '$lib/supabase';

	interface Props {
		feed: DiscoveryFeed;
		onSubscribe: (feed: DiscoveryFeed) => void;
		subscribing?: boolean;
	}

	let { feed, onSubscribe, subscribing = false }: Props = $props();

	function getFaviconUrl(feed: DiscoveryFeed): string {
		if (feed.favicon_url) return feed.favicon_url;
		if (feed.site_url) {
			try {
				const url = new URL(feed.site_url);
				return `https://www.google.com/s2/favicons?domain=${url.hostname}&sz=32`;
			} catch {
				return '';
			}
		}
		return '';
	}

	function getInitial(feed: DiscoveryFeed): string {
		const text = feed.title || feed.url;
		return text.charAt(0).toUpperCase();
	}

	const faviconUrl = $derived(getFaviconUrl(feed));
</script>

<div class="p-4 rounded-xl border border-[var(--color-border)] bg-[var(--color-bg)] hover:border-[var(--color-primary)]/30 transition-colors">
	<div class="flex items-start gap-3">
		<!-- Favicon -->
		<div class="w-10 h-10 rounded-lg bg-[var(--color-border)] flex items-center justify-center flex-shrink-0 overflow-hidden">
			{#if faviconUrl}
				<img
					src={faviconUrl}
					alt=""
					class="w-6 h-6"
					onerror={(e) => {
						const target = e.target as HTMLImageElement;
						target.style.display = 'none';
						target.parentElement!.innerHTML = `<span class="text-sm font-medium text-[var(--color-text-secondary)]">${getInitial(feed)}</span>`;
					}}
				/>
			{:else}
				<span class="text-sm font-medium text-[var(--color-text-secondary)]">
					{getInitial(feed)}
				</span>
			{/if}
		</div>

		<!-- Content -->
		<div class="flex-1 min-w-0">
			<div class="flex items-start justify-between gap-2">
				<div class="min-w-0">
					<h3 class="font-medium text-[var(--color-text)] truncate">
						{feed.title || new URL(feed.url).hostname}
					</h3>
					{#if feed.description}
						<p class="text-sm text-[var(--color-text-secondary)] line-clamp-2 mt-0.5">
							{feed.description}
						</p>
					{/if}
				</div>
			</div>

			<!-- Stats and badges -->
			<div class="mt-2 flex items-center gap-2 flex-wrap">
				<!-- Subscriber count -->
				<span class="inline-flex items-center gap-1 text-xs text-[var(--color-text-secondary)]">
					<svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
						<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z"></path>
					</svg>
					{feed.subscriber_count} {feed.subscriber_count === 1 ? 'reader' : 'readers'}
				</span>

				<!-- Indie Human badge -->
				{#if feed.is_indie_human}
					<span class="inline-flex items-center gap-1 px-2 py-0.5 text-xs font-medium rounded-full bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 border border-emerald-500/20">
						<svg class="w-3 h-3" fill="currentColor" viewBox="0 0 20 20">
							<path fill-rule="evenodd" d="M10 9a3 3 0 100-6 3 3 0 000 6zm-7 9a7 7 0 1114 0H3z" clip-rule="evenodd"></path>
						</svg>
						Indie Human
					</span>
				{/if}

				<!-- Tags -->
				{#each feed.tags.slice(0, 3) as tag}
					<span class="px-2 py-0.5 text-xs rounded-full bg-[var(--color-border)] text-[var(--color-text-secondary)]">
						#{tag.name}
					</span>
				{/each}
			</div>
		</div>

		<!-- Subscribe button -->
		<button
			onclick={() => onSubscribe(feed)}
			disabled={feed.is_subscribed || subscribing}
			class="flex-shrink-0 px-3 py-1.5 text-sm font-medium rounded-lg transition-colors {feed.is_subscribed
				? 'bg-[var(--color-primary)]/10 text-[var(--color-primary)] cursor-default'
				: 'bg-[var(--color-primary)] text-white hover:bg-[var(--color-primary-hover)]'} disabled:opacity-50"
		>
			{#if subscribing}
				<svg class="animate-spin h-4 w-4" viewBox="0 0 24 24">
					<circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4" fill="none"></circle>
					<path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
				</svg>
			{:else if feed.is_subscribed}
				Subscribed
			{:else}
				+ Subscribe
			{/if}
		</button>
	</div>
</div>
