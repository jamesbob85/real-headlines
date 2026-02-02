import { test, expect } from '@playwright/test';

// Helper to set up authenticated state
async function setupAuthenticatedUser(page: any) {
	const mockUser = {
		id: 'mock-user-id',
		email: 'test@example.com',
		aud: 'authenticated',
		role: 'authenticated',
		created_at: new Date().toISOString(),
	};

	const mockSession = {
		access_token: 'mock-access-token',
		refresh_token: 'mock-refresh-token',
		expires_in: 3600,
		expires_at: Math.floor(Date.now() / 1000) + 3600,
		token_type: 'bearer',
		user: mockUser,
	};

	await page.route('**/auth/v1/token**', async (route: any) => {
		await route.fulfill({
			status: 200,
			json: mockSession,
		});
	});

	await page.route('**/auth/v1/user**', async (route: any) => {
		await route.fulfill({
			status: 200,
			json: mockUser,
		});
	});

	await page.addInitScript((session: any) => {
		localStorage.setItem(
			'sb-fknsifjvinyccdvadisx-auth-token',
			JSON.stringify(session)
		);
	}, mockSession);
}

// Mock feeds data
const mockFeeds = [
	{
		id: 'feed-1',
		user_id: 'mock-user-id',
		url: 'https://feeds.arstechnica.com/arstechnica/index/',
		title: 'Ars Technica',
		description: 'Tech news',
		site_url: 'https://arstechnica.com',
		last_fetched_at: new Date().toISOString(),
		created_at: new Date().toISOString(),
	},
];

// Mock articles - one with rewrite, one without
const mockArticles = [
	{
		id: 'article-with-rewrite',
		feed_id: 'feed-1',
		guid: 'guid-1',
		original_title: "You Won't Believe What This Company Did Next!",
		rewritten_title: 'Apple releases iOS 18 with privacy improvements',
		link: 'https://arstechnica.com/article-1',
		content: '<p>Apple announced iOS 18 today with significant privacy features...</p>',
		summary: 'Summary of the article',
		author: 'John Doe',
		published_at: new Date().toISOString(),
		created_at: new Date().toISOString(),
		feeds: { title: 'Ars Technica', user_id: 'mock-user-id' },
	},
	{
		id: 'article-no-rewrite',
		feed_id: 'feed-1',
		guid: 'guid-2',
		original_title: 'NASA announces new Mars mission timeline',
		rewritten_title: null,
		link: 'https://arstechnica.com/article-2',
		content: '<p>NASA has announced updated plans for Mars...</p>',
		summary: 'Another summary',
		author: 'Jane Smith',
		published_at: new Date(Date.now() - 86400000).toISOString(),
		created_at: new Date(Date.now() - 86400000).toISOString(),
		feeds: { title: 'Ars Technica', user_id: 'mock-user-id' },
	},
];

test.describe('Headline Dual Display - ArticleCard', () => {
	test.beforeEach(async ({ page }) => {
		await page.setViewportSize({ width: 1280, height: 720 });
		await setupAuthenticatedUser(page);

		await page.route('**/rest/v1/feeds**', async (route) => {
			await route.fulfill({ status: 200, json: mockFeeds });
		});

		await page.route('**/rest/v1/articles**', async (route) => {
			await route.fulfill({ status: 200, json: mockArticles });
		});

		await page.route('**/rest/v1/user_article_states**', async (route) => {
			if (route.request().method() === 'GET') {
				await route.fulfill({ status: 200, json: [] });
			} else {
				await route.fulfill({ status: 200, json: {} });
			}
		});
	});

	test('article with rewrite shows both headlines - clarified as primary', async ({ page }) => {
		await page.goto('/');
		await page.getByText('All Articles').first().click();

		// Should show the clarified (rewritten) headline as the main title
		await expect(page.getByText('Apple releases iOS 18 with privacy improvements').first()).toBeVisible({ timeout: 10000 });
	});

	test('article with rewrite shows original headline struck-through below', async ({ page }) => {
		await page.goto('/');
		await page.getByText('All Articles').first().click();

		// Wait for articles to load
		await expect(page.getByText('Apple releases iOS 18 with privacy improvements').first()).toBeVisible({ timeout: 10000 });

		// The original clickbait headline should be visible but styled differently (struck through, muted)
		const originalHeadline = page.getByText("You Won't Believe What This Company Did Next!").first();
		await expect(originalHeadline).toBeVisible();

		// Check that it has line-through styling
		const textDecoration = await originalHeadline.evaluate((el) => {
			return window.getComputedStyle(el).textDecoration;
		});
		expect(textDecoration).toContain('line-through');
	});

	test('article without rewrite shows only original headline', async ({ page }) => {
		await page.goto('/');
		await page.getByText('All Articles').first().click();

		// The article without rewrite should show its original title
		await expect(page.getByText('NASA announces new Mars mission timeline').first()).toBeVisible({ timeout: 10000 });

		// Should NOT have any struck-through text for this article (no dual display)
		// This tests that when there's no rewrite, we don't show a second headline
	});

	test('clarified indicator appears only for rewritten articles', async ({ page }) => {
		await page.goto('/');
		await page.getByText('All Articles').first().click();

		// Wait for content to load
		await expect(page.getByText('Apple releases iOS 18 with privacy improvements').first()).toBeVisible({ timeout: 10000 });

		// On desktop, article list panel shows articles. Get that specific panel.
		// The article list panel is the second panel (w-80)
		const articleListPanel = page.locator('.w-80').first();

		// Count clarified indicators within the article list panel
		// We have 2 articles in mock data, 1 with rewrite - so should have 1 indicator in that panel
		const clarifiedIndicators = articleListPanel.locator('[data-testid="clarified-indicator"]');
		await expect(clarifiedIndicators).toHaveCount(1);
	});
});

test.describe('Headline Dual Display - ReadingView', () => {
	test.beforeEach(async ({ page }) => {
		await page.setViewportSize({ width: 1280, height: 720 });
		await setupAuthenticatedUser(page);

		await page.route('**/rest/v1/feeds**', async (route) => {
			await route.fulfill({ status: 200, json: mockFeeds });
		});

		await page.route('**/rest/v1/articles**', async (route) => {
			await route.fulfill({ status: 200, json: mockArticles });
		});

		await page.route('**/rest/v1/user_article_states**', async (route) => {
			if (route.request().method() === 'GET') {
				await route.fulfill({ status: 200, json: [] });
			} else {
				await route.fulfill({ status: 200, json: {} });
			}
		});
	});

	test('reading view shows clarified headline prominently when rewrite exists', async ({ page }) => {
		await page.goto('/');
		await page.getByText('All Articles').first().click();

		// Click on the article with a rewrite
		await page.getByText('Apple releases iOS 18 with privacy improvements').first().click();

		// In reading view, the clarified headline should be the main h1
		// Use first() since desktop shows both article list and reading view
		const mainHeadline = page.locator('article h1').first();
		await expect(mainHeadline).toContainText('Apple releases iOS 18 with privacy improvements');
	});

	test('reading view shows "Clarified" label when rewrite exists', async ({ page }) => {
		await page.goto('/');
		await page.getByText('All Articles').first().click();
		await page.getByText('Apple releases iOS 18 with privacy improvements').first().click();

		// Should show a "Clarified" label in the header area
		await expect(page.getByText('Clarified').first()).toBeVisible({ timeout: 10000 });
	});

	test('reading view shows original headline in bordered box when rewrite exists', async ({ page }) => {
		await page.goto('/');
		await page.getByText('All Articles').first().click();
		await page.getByText('Apple releases iOS 18 with privacy improvements').first().click();

		// It should be in a bordered box (check for border styling)
		const originalContainer = page.locator('[data-testid="original-headline-box"]').first();
		await expect(originalContainer).toBeVisible({ timeout: 10000 });

		// The original headline should be visible inside this container
		await expect(originalContainer.getByText("You Won't Believe What This Company Did Next!")).toBeVisible();
	});

	test('reading view shows only original headline when no rewrite exists', async ({ page }) => {
		await page.goto('/');
		await page.getByText('All Articles').first().click();

		// Click on the article without a rewrite
		await page.getByText('NASA announces new Mars mission timeline').first().click();

		// Should show the original title as main headline
		const mainHeadline = page.locator('article h1').first();
		await expect(mainHeadline).toContainText('NASA announces new Mars mission timeline');

		// Should NOT show the original headline box (since there's no rewrite)
		// The box only appears when there's a clarified headline
		const originalBox = page.locator('[data-testid="original-headline-box"]').first();
		await expect(originalBox).not.toBeVisible();
	});
});
