<script lang="ts">
	import type { FeedCategory } from '$lib/supabase';

	type FilterType = 'popular' | 'new' | 'indie' | 'category';

	interface Props {
		categories: FeedCategory[];
		selectedFilter: FilterType;
		selectedCategoryId: string | null;
		onSelectFilter: (filter: FilterType, categoryId?: string) => void;
	}

	let { categories, selectedFilter, selectedCategoryId, onSelectFilter }: Props = $props();

	const specialFilters = [
		{ id: 'popular', name: 'Popular', icon: '★' },
		{ id: 'new', name: 'New Feeds', icon: '🆕' },
		{ id: 'indie', name: 'Indie Blogs', icon: '👤' }
	] as const;
</script>

<nav class="space-y-1">
	<!-- Special filters -->
	{#each specialFilters as filter}
		<button
			onclick={() => onSelectFilter(filter.id as FilterType)}
			class="w-full px-3 py-2 text-left rounded-lg flex items-center gap-2 transition-colors {selectedFilter === filter.id
				? 'bg-[var(--color-primary)]/10 text-[var(--color-primary)]'
				: 'text-[var(--color-text-secondary)] hover:bg-[var(--color-bg)] hover:text-[var(--color-text)]'}"
		>
			<span class="w-5 text-center">{filter.icon}</span>
			<span class="font-medium">{filter.name}</span>
		</button>
	{/each}

	<!-- Divider -->
	<div class="h-px bg-[var(--color-border)] my-2"></div>

	<!-- Categories -->
	{#each categories as category}
		<button
			onclick={() => onSelectFilter('category', category.id)}
			class="w-full px-3 py-2 text-left rounded-lg flex items-center gap-2 transition-colors {selectedFilter === 'category' && selectedCategoryId === category.id
				? 'bg-[var(--color-primary)]/10 text-[var(--color-primary)]'
				: 'text-[var(--color-text-secondary)] hover:bg-[var(--color-bg)] hover:text-[var(--color-text)]'}"
		>
			<span class="w-5 text-center">{category.icon || '📁'}</span>
			<span class="font-medium">{category.name}</span>
		</button>
	{/each}
</nav>
