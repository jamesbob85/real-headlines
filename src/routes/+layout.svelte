<script lang="ts">
	import '../app.css';
	import { onMount } from 'svelte';
	import { auth } from '$lib/stores/auth';
	import { articles } from '$lib/stores/articles';

	let { children } = $props();

	onMount(() => {
		auth.initialize();

		// Sync pending changes when coming back online
		const handleOnline = () => {
			articles.syncPending();
		};

		window.addEventListener('online', handleOnline);

		return () => {
			window.removeEventListener('online', handleOnline);
		};
	});
</script>

<svelte:head>
	<meta name="viewport" content="width=device-width, initial-scale=1" />
	<meta name="theme-color" content="#3b82f6" />
	<meta name="description" content="RSS reader that cuts through the clickbait" />
	<link rel="manifest" href="/manifest.json" />
	<link rel="apple-touch-icon" href="/icon-192.png" />
	<title>Real Headlines</title>
</svelte:head>

{@render children()}
