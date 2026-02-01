<script lang="ts">
	import { onMount } from 'svelte';
	import { goto } from '$app/navigation';
	import { supabase } from '$lib/supabase';

	let error = $state('');

	onMount(async () => {
		const hashParams = new URLSearchParams(window.location.hash.slice(1));
		const accessToken = hashParams.get('access_token');
		const refreshToken = hashParams.get('refresh_token');

		if (accessToken && refreshToken) {
			const { error: sessionError } = await supabase.auth.setSession({
				access_token: accessToken,
				refresh_token: refreshToken
			});

			if (sessionError) {
				error = sessionError.message;
			} else {
				goto('/');
			}
		} else {
			// Try to get session from URL params (for email confirmation)
			const { error: exchangeError } = await supabase.auth.exchangeCodeForSession(
				window.location.href
			);

			if (exchangeError) {
				error = 'Invalid or expired link. Please try logging in again.';
			} else {
				goto('/');
			}
		}
	});
</script>

<div class="min-h-screen flex items-center justify-center bg-[var(--color-bg)] px-4">
	<div class="text-center">
		{#if error}
			<div class="bg-[var(--color-bg-secondary)] rounded-2xl shadow-lg border border-[var(--color-border)] p-8 max-w-md">
				<div class="w-12 h-12 mx-auto mb-4 rounded-full bg-red-500/10 flex items-center justify-center">
					<svg class="w-6 h-6 text-red-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
						<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
					</svg>
				</div>
				<h1 class="text-xl font-bold text-[var(--color-text)] mb-2">Authentication Error</h1>
				<p class="text-[var(--color-text-secondary)] mb-6">{error}</p>
				<a
					href="/auth/login"
					class="inline-block py-2 px-4 rounded-lg bg-[var(--color-primary)] text-white font-medium hover:bg-[var(--color-primary-hover)] transition-all"
				>
					Try again
				</a>
			</div>
		{:else}
			<div class="flex flex-col items-center gap-4">
				<svg class="animate-spin h-8 w-8 text-[var(--color-primary)]" viewBox="0 0 24 24">
					<circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4" fill="none"></circle>
					<path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
				</svg>
				<p class="text-[var(--color-text-secondary)]">Signing you in...</p>
			</div>
		{/if}
	</div>
</div>
