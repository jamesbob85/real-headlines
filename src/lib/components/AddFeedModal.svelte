<script lang="ts">
	interface Props {
		open: boolean;
		onClose: () => void;
		onAdd: (url: string) => Promise<void>;
	}

	let { open, onClose, onAdd }: Props = $props();

	let url = $state('');
	let loading = $state(false);
	let error = $state('');

	async function handleSubmit(e: Event) {
		e.preventDefault();
		if (!url.trim()) return;

		loading = true;
		error = '';

		try {
			await onAdd(url.trim());
			url = '';
			onClose();
		} catch (err) {
			error = err instanceof Error ? err.message : 'Failed to add feed';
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
	<!-- svelte-ignore a11y_no_noninteractive_element_interactions -->
	<!-- Backdrop -->
	<div
		class="fixed inset-0 bg-black/50 backdrop-blur-sm z-50 flex items-center justify-center p-4"
		onclick={handleBackdropClick}
		onkeydown={(e) => e.key === 'Escape' && onClose()}
		role="dialog"
		aria-modal="true"
		aria-labelledby="modal-title"
		tabindex="-1"
	>
		<!-- Modal -->
		<div class="bg-[var(--color-bg-secondary)] rounded-2xl shadow-xl border border-[var(--color-border)] w-full max-w-md">
			<div class="p-6">
				<div class="flex items-center justify-between mb-6">
					<h2 id="modal-title" class="text-xl font-bold text-[var(--color-text)]">Add Feed</h2>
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

				<form onsubmit={handleSubmit}>
					<div class="mb-6">
						<label for="feed-url" class="block text-sm font-medium text-[var(--color-text)] mb-2">
							Feed URL
						</label>
						<input
							id="feed-url"
							type="url"
							bind:value={url}
							placeholder="https://example.com/feed.xml"
							required
							disabled={loading}
							class="w-full px-4 py-3 rounded-lg border border-[var(--color-border)] bg-[var(--color-bg)] text-[var(--color-text)] placeholder-[var(--color-text-secondary)] focus:outline-none focus:ring-2 focus:ring-[var(--color-primary)] focus:border-transparent transition-all disabled:opacity-50"
						/>
						<p class="mt-2 text-sm text-[var(--color-text-secondary)]">
							Enter an RSS or Atom feed URL
						</p>
					</div>

					{#if error}
						<div class="mb-6 p-4 rounded-lg bg-red-500/10 border border-red-500/20">
							<p class="text-sm text-red-600 dark:text-red-400">{error}</p>
						</div>
					{/if}

					<div class="flex gap-3">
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
									Adding...
								</span>
							{:else}
								Add Feed
							{/if}
						</button>
					</div>
				</form>
			</div>
		</div>
	</div>
{/if}
