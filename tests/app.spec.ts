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

	// Mock auth session endpoint
	await page.route('**/auth/v1/token**', async (route: any) => {
		await route.fulfill({
			status: 200,
			json: mockSession,
		});
	});

	// Mock user endpoint
	await page.route('**/auth/v1/user**', async (route: any) => {
		await route.fulfill({
			status: 200,
			json: mockUser,
		});
	});

	// Set the session in localStorage before navigating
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

// Mock articles data
const mockArticles = [
	{
		id: 'article-1',
		feed_id: 'feed-1',
		guid: 'guid-1',
		original_title: "You Won't Believe What Happened!",
		rewritten_title: 'Apple announces new privacy features',
		link: 'https://arstechnica.com/article-1',
		content: '<p>Article content here...</p>',
		summary: 'Summary of the article',
		author: 'John Doe',
		published_at: new Date().toISOString(),
		created_at: new Date().toISOString(),
		feeds: { title: 'Ars Technica', user_id: 'mock-user-id' },
	},
	{
		id: 'article-2',
		feed_id: 'feed-1',
		guid: 'guid-2',
		original_title: 'Regular headline here',
		rewritten_title: null,
		link: 'https://arstechnica.com/article-2',
		content: null,
		summary: 'Another summary',
		author: 'Jane Smith',
		published_at: new Date(Date.now() - 86400000).toISOString(),
		created_at: new Date(Date.now() - 86400000).toISOString(),
		feeds: { title: 'Ars Technica', user_id: 'mock-user-id' },
	},
];

test.describe('Main App - Desktop', () => {
	test.beforeEach(async ({ page }) => {
		// Set desktop viewport
		await page.setViewportSize({ width: 1280, height: 720 });

		await setupAuthenticatedUser(page);

		// Mock feeds endpoint
		await page.route('**/rest/v1/feeds**', async (route) => {
			await route.fulfill({ status: 200, json: mockFeeds });
		});

		// Mock articles endpoint
		await page.route('**/rest/v1/articles**', async (route) => {
			await route.fulfill({ status: 200, json: mockArticles });
		});

		// Mock read states
		await page.route('**/rest/v1/user_article_states**', async (route) => {
			if (route.request().method() === 'GET') {
				await route.fulfill({ status: 200, json: [] });
			} else {
				await route.fulfill({ status: 200, json: {} });
			}
		});
	});

	test('should display feed list heading', async ({ page }) => {
		await page.goto('/');

		// Wait for app to load and use first() to handle desktop/mobile duplicate
		await expect(page.getByRole('heading', { name: 'Feeds' }).first()).toBeVisible({ timeout: 10000 });
	});

	test('should display All Articles option', async ({ page }) => {
		await page.goto('/');

		await expect(page.getByText('All Articles').first()).toBeVisible({ timeout: 10000 });
	});

	test('should show add feed button', async ({ page }) => {
		await page.goto('/');

		await expect(page.getByRole('button', { name: 'Add feed' }).first()).toBeVisible({ timeout: 10000 });
	});

	test('should open add feed modal', async ({ page }) => {
		await page.goto('/');
		await page.getByRole('button', { name: 'Add feed' }).first().click();

		await expect(page.getByRole('dialog')).toBeVisible();
		await expect(page.getByRole('heading', { name: 'Add Feed' })).toBeVisible();
		await expect(page.getByPlaceholder('https://example.com/feed.xml')).toBeVisible();
	});

	test('should close modal on cancel', async ({ page }) => {
		await page.goto('/');
		await page.getByRole('button', { name: 'Add feed' }).first().click();
		await expect(page.getByRole('dialog')).toBeVisible();

		await page.getByRole('button', { name: 'Cancel' }).click();

		await expect(page.getByRole('dialog')).not.toBeVisible();
	});

	test('should close modal on escape key', async ({ page }) => {
		await page.goto('/');
		await page.getByRole('button', { name: 'Add feed' }).first().click();
		await expect(page.getByRole('dialog')).toBeVisible();

		await page.keyboard.press('Escape');

		await expect(page.getByRole('dialog')).not.toBeVisible();
	});

	test('should show reading view empty state', async ({ page }) => {
		await page.goto('/');

		await expect(page.getByText('Select an article')).toBeVisible({ timeout: 10000 });
		await expect(page.getByText('Choose an article from the list to start reading')).toBeVisible();
	});

	test('should display clarified indicator for rewritten headlines', async ({ page }) => {
		await page.goto('/');

		// Click All Articles to load articles
		await page.getByText('All Articles').first().click();

		// Check for the clarified indicator (checkmark) instead of a "Clarified" badge in card
		await expect(page.locator('[data-testid="clarified-indicator"]').first()).toBeVisible({ timeout: 10000 });
	});

	test('should show rewritten title instead of clickbait as primary', async ({ page }) => {
		await page.goto('/');
		await page.getByText('All Articles').first().click();

		// Should show rewritten title as the primary headline (use first() as it appears in both panels)
		await expect(page.getByText('Apple announces new privacy features').first()).toBeVisible({ timeout: 10000 });

		// Original should be visible but struck-through (dual display)
		const originalHeadline = page.getByText("You Won't Believe What Happened!").first();
		await expect(originalHeadline).toBeVisible();
		// Verify it's styled as struck-through
		const textDecoration = await originalHeadline.evaluate((el) => {
			return window.getComputedStyle(el).textDecoration;
		});
		expect(textDecoration).toContain('line-through');
	});

	test('should show sign out button', async ({ page }) => {
		await page.goto('/');

		await expect(page.getByText('Sign out').first()).toBeVisible({ timeout: 10000 });
	});

	test('should show refresh button in article list', async ({ page }) => {
		await page.goto('/');

		await expect(page.getByRole('button', { name: 'Refresh' })).toBeVisible({ timeout: 10000 });
	});

	test('should show three panel layout on desktop', async ({ page }) => {
		await page.goto('/');

		// Feed panel
		await expect(page.getByRole('heading', { name: 'Feeds' }).first()).toBeVisible({ timeout: 10000 });
		// Article list panel
		await expect(page.getByRole('heading', { name: 'All Articles' })).toBeVisible();
		// Reading panel
		await expect(page.getByText('Select an article')).toBeVisible();
	});
});

test.describe('Mobile Layout', () => {
	test.beforeEach(async ({ page }) => {
		// Set mobile viewport
		await page.setViewportSize({ width: 375, height: 667 });

		await setupAuthenticatedUser(page);

		await page.route('**/rest/v1/feeds**', async (route) => {
			await route.fulfill({ status: 200, json: mockFeeds });
		});

		await page.route('**/rest/v1/articles**', async (route) => {
			await route.fulfill({ status: 200, json: mockArticles });
		});

		await page.route('**/rest/v1/user_article_states**', async (route) => {
			await route.fulfill({ status: 200, json: [] });
		});
	});

	test('should show mobile header with app name', async ({ page }) => {
		await page.goto('/');

		// Mobile header should show "Real Headlines"
		await expect(page.getByRole('heading', { name: 'Real Headlines' })).toBeVisible({ timeout: 10000 });
	});

	test('should show feeds panel by default', async ({ page }) => {
		await page.goto('/');

		// Target the mobile container specifically (md:hidden class)
		const mobileContainer = page.locator('.md\\:hidden').last();
		await expect(mobileContainer.getByRole('heading', { name: 'Feeds' })).toBeVisible({ timeout: 10000 });
		await expect(mobileContainer.getByText('All Articles')).toBeVisible();
	});

	test('should navigate to articles when clicking All Articles', async ({ page }) => {
		await page.goto('/');

		// Target the mobile container specifically
		const mobileContainer = page.locator('.md\\:hidden').last();
		await expect(mobileContainer.getByText('All Articles')).toBeVisible({ timeout: 10000 });

		await mobileContainer.getByText('All Articles').click();

		// Should show back button
		await expect(page.getByRole('button', { name: 'Back to feeds' })).toBeVisible({ timeout: 5000 });
		// Should show article list header
		await expect(page.getByRole('heading', { name: 'All Articles' })).toBeVisible();
	});

	test('should navigate back to feeds from articles', async ({ page }) => {
		await page.goto('/');

		// Target the mobile container specifically
		const mobileContainer = page.locator('.md\\:hidden').last();
		await expect(mobileContainer.getByText('All Articles')).toBeVisible({ timeout: 10000 });

		// Go to articles
		await mobileContainer.getByText('All Articles').click();
		await expect(page.getByRole('button', { name: 'Back to feeds' })).toBeVisible({ timeout: 5000 });

		// Go back
		await page.getByRole('button', { name: 'Back to feeds' }).click();

		// Should be back at feeds view - target mobile container
		await expect(mobileContainer.getByRole('heading', { name: 'Feeds' })).toBeVisible();
	});

	test('should show sign out in mobile header', async ({ page }) => {
		await page.goto('/');

		// Mobile header sign out button (has title attribute)
		await expect(page.getByTitle('Sign out')).toBeVisible({ timeout: 10000 });
	});
});
