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

const mockFeeds = [
	{
		id: 'feed-1',
		user_id: 'mock-user-id',
		url: 'https://example.com/feed',
		title: 'Test Feed',
		description: 'Test feed description',
		site_url: 'https://example.com',
		last_fetched_at: new Date().toISOString(),
		created_at: new Date().toISOString(),
	},
];

const mockArticles = [
	{
		id: 'article-1',
		feed_id: 'feed-1',
		guid: 'guid-1',
		original_title: 'First Article Title',
		rewritten_title: 'Clarified First Article',
		link: 'https://example.com/article-1',
		content: '<p>Article content here...</p>',
		summary: 'Summary of the article',
		author: 'John Doe',
		published_at: new Date().toISOString(),
		created_at: new Date().toISOString(),
		feeds: { title: 'Test Feed', user_id: 'mock-user-id' },
	},
	{
		id: 'article-2',
		feed_id: 'feed-1',
		guid: 'guid-2',
		original_title: 'Second Article Title',
		rewritten_title: null,
		link: 'https://example.com/article-2',
		content: '<p>Second article content...</p>',
		summary: 'Another summary',
		author: 'Jane Smith',
		published_at: new Date(Date.now() - 86400000).toISOString(),
		created_at: new Date(Date.now() - 86400000).toISOString(),
		feeds: { title: 'Test Feed', user_id: 'mock-user-id' },
	},
];

test.describe('Star/Save Articles', () => {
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

	test('star button is visible in article card', async ({ page }) => {
		await page.goto('/');
		await page.getByText('All Articles').first().click();

		// Wait for articles to load
		await expect(page.getByText('Clarified First Article').first()).toBeVisible({ timeout: 10000 });

		// Star button should be visible in article list
		const starButtons = page.locator('[data-testid="star-button"]');
		await expect(starButtons.first()).toBeVisible();
	});

	test('star button is visible in reading view', async ({ page }) => {
		await page.goto('/');
		await page.getByText('All Articles').first().click();
		await expect(page.getByText('Clarified First Article').first()).toBeVisible({ timeout: 10000 });

		// Click on the article card to open it in reading view
		await page.locator('div[role="button"]').filter({ hasText: 'Clarified First Article' }).first().click();

		// Star button should be visible in reading view header (use first() to avoid strict mode with mobile view)
		const starButton = page.locator('[data-testid="star-button-reading"]').first();
		await expect(starButton).toBeVisible({ timeout: 10000 });
	});

	test('clicking star button toggles starred state', async ({ page }) => {
		await page.goto('/');
		await page.getByText('All Articles').first().click();
		await expect(page.getByText('Clarified First Article').first()).toBeVisible({ timeout: 10000 });

		// Get the star button for first article
		const starButton = page.locator('[data-testid="star-button"]').first();

		// Initially should show empty star (not starred)
		await expect(starButton.locator('[data-starred="false"]')).toBeVisible();

		// Click to star
		await starButton.click();

		// Should now show filled star (starred)
		await expect(starButton.locator('[data-starred="true"]')).toBeVisible();

		// Click again to unstar
		await starButton.click();

		// Should be back to empty star
		await expect(starButton.locator('[data-starred="false"]')).toBeVisible();
	});

	test('starred state is reflected in reading view', async ({ page }) => {
		await page.goto('/');
		await page.getByText('All Articles').first().click();
		await expect(page.getByText('Clarified First Article').first()).toBeVisible({ timeout: 10000 });

		// Star from article list
		const listStarButton = page.locator('[data-testid="star-button"]').first();
		await expect(listStarButton.locator('[data-starred="false"]')).toBeVisible();
		await listStarButton.click();

		// Wait for starred state to update in the list
		await expect(listStarButton.locator('[data-starred="true"]')).toBeVisible({ timeout: 5000 });

		// Open the article by clicking the article card
		await page.locator('div[role="button"]').filter({ hasText: 'Clarified First Article' }).first().click();

		// Reading view star button should show starred state (use first() to avoid strict mode with mobile view)
		const readingStarButton = page.locator('[data-testid="star-button-reading"]').first();
		await expect(readingStarButton.locator('[data-starred="true"]')).toBeVisible({ timeout: 10000 });
	});

	test('star button has accessible label', async ({ page }) => {
		await page.goto('/');
		await page.getByText('All Articles').first().click();
		await expect(page.getByText('Clarified First Article').first()).toBeVisible({ timeout: 10000 });

		const starButton = page.locator('[data-testid="star-button"]').first();
		await expect(starButton).toHaveAttribute('title', /star|save/i);
	});
});
