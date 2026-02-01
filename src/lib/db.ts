import Dexie, { type Table } from 'dexie';

// Cached article for offline reading
export interface CachedArticle {
	id: string;
	feed_id: string;
	feed_title: string;
	guid: string;
	original_title: string;
	rewritten_title: string | null;
	link: string;
	content: string | null;
	summary: string | null;
	author: string | null;
	published_at: string | null;
	cached_at: string;
	is_read: boolean;
}

// Pending read state sync
export interface PendingSync {
	id?: number;
	article_id: string;
	is_read: boolean;
	timestamp: string;
}

class RealHeadlinesDB extends Dexie {
	articles!: Table<CachedArticle, string>;
	pendingSync!: Table<PendingSync, number>;

	constructor() {
		super('RealHeadlinesDB');

		this.version(1).stores({
			articles: 'id, feed_id, published_at, cached_at',
			pendingSync: '++id, article_id'
		});
	}
}

export const db = new RealHeadlinesDB();

// Cache an article for offline reading
export async function cacheArticle(article: CachedArticle): Promise<void> {
	await db.articles.put({
		...article,
		cached_at: new Date().toISOString()
	});
}

// Get cached articles
export async function getCachedArticles(feedId?: string): Promise<CachedArticle[]> {
	let query = db.articles.orderBy('published_at').reverse();

	if (feedId) {
		return db.articles
			.where('feed_id')
			.equals(feedId)
			.reverse()
			.sortBy('published_at');
	}

	return query.toArray();
}

// Get a single cached article
export async function getCachedArticle(id: string): Promise<CachedArticle | undefined> {
	return db.articles.get(id);
}

// Update read state locally and queue for sync
export async function updateReadState(articleId: string, isRead: boolean): Promise<void> {
	// Update local cache
	await db.articles.update(articleId, { is_read: isRead });

	// Queue for sync when online
	await db.pendingSync.add({
		article_id: articleId,
		is_read: isRead,
		timestamp: new Date().toISOString()
	});
}

// Get pending syncs
export async function getPendingSync(): Promise<PendingSync[]> {
	return db.pendingSync.toArray();
}

// Clear pending syncs after successful sync
export async function clearPendingSync(ids: number[]): Promise<void> {
	await db.pendingSync.bulkDelete(ids);
}

// Clean up old cached articles (keep last 500)
export async function cleanupCache(): Promise<void> {
	const count = await db.articles.count();
	if (count > 500) {
		const toDelete = await db.articles
			.orderBy('cached_at')
			.limit(count - 500)
			.primaryKeys();
		await db.articles.bulkDelete(toDelete);
	}
}

// Check if we're online
export function isOnline(): boolean {
	return typeof navigator !== 'undefined' ? navigator.onLine : true;
}
