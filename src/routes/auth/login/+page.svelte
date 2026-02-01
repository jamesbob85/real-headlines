<script lang="ts">
	import { supabase } from '$lib/supabase';

	let email = $state('');
	let loading = $state(false);
	let message = $state('');
	let error = $state('');

	async function handleLogin(e: Event) {
		e.preventDefault();
		loading = true;
		error = '';
		message = '';

		const { error: authError } = await supabase.auth.signInWithOtp({
			email,
			options: {
				emailRedirectTo: `${window.location.origin}/auth/callback`
			}
		});

		if (authError) {
			error = authError.message;
		} else {
			message = 'Check your email for the login link!';
		}

		loading = false;
	}
</script>

<div class="min-h-screen flex items-center justify-center bg-[var(--color-bg)] px-4">
	<div class="w-full max-w-md">
		<div class="bg-[var(--color-bg-secondary)] rounded-2xl shadow-lg border border-[var(--color-border)] p-8">
			<div class="text-center mb-8">
				<h1 class="text-2xl font-bold text-[var(--color-text)]">Real Headlines</h1>
				<p class="text-[var(--color-text-secondary)] mt-2">
					RSS reader that cuts through the clickbait
				</p>
			</div>

			<form onsubmit={handleLogin} class="space-y-6">
				<div>
					<label for="email" class="block text-sm font-medium text-[var(--color-text)] mb-2">
						Email address
					</label>
					<input
						id="email"
						type="email"
						bind:value={email}
						required
						disabled={loading}
						placeholder="you@example.com"
						class="w-full px-4 py-3 rounded-lg border border-[var(--color-border)] bg-[var(--color-bg)] text-[var(--color-text)] placeholder-[var(--color-text-secondary)] focus:outline-none focus:ring-2 focus:ring-[var(--color-primary)] focus:border-transparent transition-all disabled:opacity-50"
					/>
				</div>

				<button
					type="submit"
					disabled={loading}
					class="w-full py-3 px-4 rounded-lg bg-[var(--color-primary)] text-white font-medium hover:bg-[var(--color-primary-hover)] focus:outline-none focus:ring-2 focus:ring-[var(--color-primary)] focus:ring-offset-2 transition-all disabled:opacity-50 disabled:cursor-not-allowed"
				>
					{#if loading}
						<span class="inline-flex items-center gap-2">
							<svg class="animate-spin h-4 w-4" viewBox="0 0 24 24">
								<circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4" fill="none"></circle>
								<path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
							</svg>
							Sending...
						</span>
					{:else}
						Send magic link
					{/if}
				</button>
			</form>

			{#if message}
				<div class="mt-6 p-4 rounded-lg bg-green-500/10 border border-green-500/20">
					<p class="text-sm text-green-600 dark:text-green-400 text-center">{message}</p>
				</div>
			{/if}

			{#if error}
				<div class="mt-6 p-4 rounded-lg bg-red-500/10 border border-red-500/20">
					<p class="text-sm text-red-600 dark:text-red-400 text-center">{error}</p>
				</div>
			{/if}

			<p class="mt-8 text-center text-sm text-[var(--color-text-secondary)]">
				No password needed. We'll send you a magic link.
			</p>
		</div>
	</div>
</div>
