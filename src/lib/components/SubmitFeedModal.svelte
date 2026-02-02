<script lang="ts">
	import { supabase, type FeedCategory } from '$lib/supabase';
	import { auth } from '$lib/stores/auth';

	interface Props {
		open: boolean;
		onClose: () => void;
	}

	let { open, onClose }: Props = $props();

	let url = $state('');
	let note = $state('');
	let suggestedCategory = $state('');
	let categories = $state<FeedCategory[]>([]);
	let loading = $state(false);
	let error = $state('');
	let success = $state(false);

	// Load categories when modal opens
	$effect(() => {
		if (open) {
			loadCategories();
			// Reset state
			url = '';
			note = '';
			suggestedCategory = '';
			error = '';
			success = false;
		}
	});

	async function loadCategories() {
		const { data } = await supabase
			.from('feed_categories')
			.select('*')
			.order('display_order', { ascending: true });

		if (data) {
			categories = data;
		}
	}

	async function handleSubmit(e: Event) {
		e.preventDefault();
		if (!url.trim()) return;

		loading = true;
		error = '';

		try {
			const { data: { session } } = await supabase.auth.getSession();

			const response = await fetch(
				'https://fknsifjvinyccdvadisx.supabase.co/functions/v1/submit-feed',
				{
					method: 'POST',
					headers: {
						'Content-Type': 'application/json',
						...(session?.access_token ? { 'Authorization': `Bearer ${session.access_token}` } : {})
					},
					body: JSON.stringify({
						url: url.trim(),
						note: note.trim() || null,
						suggested_category: suggestedCategory || null
					})
				}
			);

			if (!response.ok) {
				const data = await response.json();
				throw new Error(data.message || 'Failed to submit feed');
			}

			success = true;
		} catch (err) {
			error = err instanceof Error ? err.message : 'Failed to submit feed';
		} finally {
			loading = false;
		}
	}

	function handleKeydown(e: KeyboardEvent) {
		if (e.key === 'Escape') {
			onClose();
		}
	}

	function handleBackdropClick(e: MouseEvent) {
		if (e.target === e.currentTarget) {
			onClose();
		}
	}
</script>

<svelte:window onkeydown={handleKeydown} />

{#if open}
	<!-- svelte-ignore a11y_click_events_have_key_events -->
	<div
		class="fixed inset-0 bg-black/50 backdrop-blur-sm z-[60] flex items-center justify-center p-4"
		onclick={handleBackdropClick}
		role="dialog"
		aria-modal="true"
		aria-labelledby="submit-feed-title"
		tabindex="-1"
	>
		<!-- svelte-ignore a11y_click_events_have_key_events a11y_no_static_element_interactions -->
		<div
			class="bg-[var(--color-bg-secondary)] rounded-2xl shadow-xl border border-[var(--color-border)] w-full max-w-md"
			onclick={(e) => e.stopPropagation()}
		>
			<div class="p-6">
				<div class="flex items-center justify-between mb-6">
					<h2 id="submit-feed-title" class="text-xl font-bold text-[var(--color-text)]">
						Submit a Feed
					</h2>
					<button
						onclick={onClose}
						aria-label="Close"
						class="p-2 rounded-lg hover:bg-[var(--color-bg)] text-[var(--color-text-secondary)] hover:text-[var(--color-text)] transition-colors"
					>
						<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
							<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
						</svg>
					</button>
				</div>

				{#if success}
					<div class="text-center py-8">
						<div class="w-16 h-16 mx-auto mb-4 rounded-full bg-emerald-500/10 flex items-center justify-center">
							<svg class="w-8 h-8 text-emerald-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
								<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
							</svg>
						</div>
						<h3 class="text-lg font-semibold text-[var(--color-text)] mb-2">Thanks for your submission!</h3>
						<p class="text-[var(--color-text-secondary)] mb-6">
							We'll review the feed and add it to our catalog soon.
						</p>
						<button
							onclick={onClose}
							class="px-6 py-2 bg-[var(--color-primary)] text-white rounded-lg hover:bg-[var(--color-primary-hover)] transition-colors"
						>
							Done
						</button>
					</div>
				{:else}
					<form onsubmit={handleSubmit}>
						<div class="space-y-4">
							<!-- URL input -->
							<div>
								<label for="submit-url" class="block text-sm font-medium text-[var(--color-text)] mb-2">
									Feed URL *
								</label>
								<input
									id="submit-url"
									type="url"
									bind:value={url}
									placeholder="https://example.com/feed.xml"
									required
									disabled={loading}
									class="w-full px-4 py-3 rounded-lg border border-[var(--color-border)] bg-[var(--color-bg)] text-[var(--color-text)] placeholder-[var(--color-text-secondary)] focus:outline-none focus:ring-2 focus:ring-[var(--color-primary)] focus:border-transparent transition-all disabled:opacity-50"
								/>
							</div>

							<!-- Category suggestion -->
							<div>
								<label for="submit-category" class="block text-sm font-medium text-[var(--color-text)] mb-2">
									Suggested Category
								</label>
								<select
									id="submit-category"
									bind:value={suggestedCategory}
									disabled={loading}
									class="w-full px-4 py-3 rounded-lg border border-[var(--color-border)] bg-[var(--color-bg)] text-[var(--color-text)] focus:outline-none focus:ring-2 focus:ring-[var(--color-primary)] focus:border-transparent transition-all disabled:opacity-50"
								>
									<option value="">Select a category...</option>
									{#each categories as category}
										<option value={category.slug}>{category.icon} {category.name}</option>
									{/each}
								</select>
							</div>

							<!-- Note -->
							<div>
								<label for="submit-note" class="block text-sm font-medium text-[var(--color-text)] mb-2">
									Note (optional)
								</label>
								<textarea
									id="submit-note"
									bind:value={note}
									placeholder="Tell us why you like this feed..."
									rows="3"
									disabled={loading}
									class="w-full px-4 py-3 rounded-lg border border-[var(--color-border)] bg-[var(--color-bg)] text-[var(--color-text)] placeholder-[var(--color-text-secondary)] focus:outline-none focus:ring-2 focus:ring-[var(--color-primary)] focus:border-transparent transition-all disabled:opacity-50 resize-none"
								></textarea>
							</div>
						</div>

						{#if error}
							<div class="mt-4 p-4 rounded-lg bg-red-500/10 border border-red-500/20">
								<p class="text-sm text-red-600 dark:text-red-400">{error}</p>
							</div>
						{/if}

						<div class="mt-6 flex gap-3">
							<button
								type="button"
								onclick={onClose}
								disabled={loading}
								class="flex-1 py-3 px-4 rounded-lg border border-[var(--color-border)] text-[var(--color-text)] font-medium hover:bg-[var(--color-bg)] transition-colors disabled:opacity-50"
							>
								Cancel
							</button>
							<button
								type="submit"
								disabled={loading || !url.trim()}
								class="flex-1 py-3 px-4 rounded-lg bg-[var(--color-primary)] text-white font-medium hover:bg-[var(--color-primary-hover)] transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
							>
								{#if loading}
									<span class="inline-flex items-center justify-center gap-2">
										<svg class="animate-spin h-4 w-4" viewBox="0 0 24 24">
											<circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4" fill="none"></circle>
											<path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
										</svg>
										Submitting...
									</span>
								{:else}
									Submit
								{/if}
							</button>
						</div>
					</form>
				{/if}
			</div>
		</div>
	</div>
{/if}
