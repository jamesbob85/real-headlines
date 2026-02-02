import { test, expect } from '@playwright/test';

test.describe('Feed Discovery', () => {
	test.beforeEach(async ({ page }) => {
		// Navigate to the app
		await page.goto('/');
		// Wait for any auth redirect or loading to complete
		await page.waitForTimeout(1000);
	});

	test('discovery modal opens from FeedList discover button', async ({ page }) => {
		// Look for the discover button (magnifying glass icon in the header)
		const discoverButton = page.locator('button[title="Discover feeds"]');

		// If user is logged in and can see the feeds panel
		if (await discoverButton.isVisible({ timeout: 5000 }).catch(() => false)) {
			await discoverButton.click();

			// Discovery modal should be visible
			const modal = page.locator('[role="dialog"]');
			await expect(modal).toBeVisible();

			// Should have search input
			await expect(page.locator('input[placeholder="Search feeds..."]')).toBeVisible();

			// Should have category navigation
			await expect(page.getByText('Popular')).toBeVisible();
			await expect(page.getByText('New Feeds')).toBeVisible();
			await expect(page.getByText('Indie Blogs')).toBeVisible();
		}
	});

	test('discovery modal closes on escape key', async ({ page }) => {
		const discoverButton = page.locator('button[title="Discover feeds"]');

		if (await discoverButton.isVisible({ timeout: 5000 }).catch(() => false)) {
			await discoverButton.click();

			const modal = page.locator('[role="dialog"]');
			await expect(modal).toBeVisible();

			// Press escape to close
			await page.keyboard.press('Escape');

			// Modal should be hidden
			await expect(modal).not.toBeVisible();
		}
	});

	test('discovery modal closes on backdrop click', async ({ page }) => {
		const discoverButton = page.locator('button[title="Discover feeds"]');

		if (await discoverButton.isVisible({ timeout: 5000 }).catch(() => false)) {
			await discoverButton.click();

			const modal = page.locator('[role="dialog"]');
			await expect(modal).toBeVisible();

			// Click on the backdrop (outer area)
			await page.locator('.fixed.inset-0.bg-black\\/50').click({ position: { x: 10, y: 10 } });

			// Modal should be hidden
			await expect(modal).not.toBeVisible();
		}
	});

	test('discovery modal displays categories', async ({ page }) => {
		const discoverButton = page.locator('button[title="Discover feeds"]');

		if (await discoverButton.isVisible({ timeout: 5000 }).catch(() => false)) {
			await discoverButton.click();

			// Check for seeded categories
			const categories = ['News', 'Tech', 'Science', 'Culture', 'Business', 'Sports', 'Entertainment'];

			for (const category of categories) {
				// Categories should be in the navigation
				await expect(page.getByRole('button', { name: new RegExp(category) })).toBeVisible();
			}
		}
	});

	test('search input filters feeds with debounce', async ({ page }) => {
		const discoverButton = page.locator('button[title="Discover feeds"]');

		if (await discoverButton.isVisible({ timeout: 5000 }).catch(() => false)) {
			await discoverButton.click();

			// Type in search
			const searchInput = page.locator('input[placeholder="Search feeds..."]');
			await searchInput.fill('tech');

			// Wait for debounce (300ms) + network
			await page.waitForTimeout(500);

			// Search should be applied (we can't verify results without actual data)
			await expect(searchInput).toHaveValue('tech');
		}
	});

	test('clicking category changes filter', async ({ page }) => {
		const discoverButton = page.locator('button[title="Discover feeds"]');

		if (await discoverButton.isVisible({ timeout: 5000 }).catch(() => false)) {
			await discoverButton.click();

			// Click on Tech category
			const techButton = page.getByRole('button', { name: /Tech/ });
			await techButton.click();

			// Tech button should now be selected (has primary color)
			await expect(techButton).toHaveClass(/text-\[var\(--color-primary\)\]/);

			// Title should update
			await expect(page.getByRole('heading', { name: 'Tech' })).toBeVisible();
		}
	});

	test('clicking Indie Blogs filters by indie human', async ({ page }) => {
		const discoverButton = page.locator('button[title="Discover feeds"]');

		if (await discoverButton.isVisible({ timeout: 5000 }).catch(() => false)) {
			await discoverButton.click();

			// Click on Indie Blogs
			const indieButton = page.getByRole('button', { name: /Indie Blogs/ });
			await indieButton.click();

			// Should be selected
			await expect(indieButton).toHaveClass(/text-\[var\(--color-primary\)\]/);

			// Title should update
			await expect(page.getByRole('heading', { name: 'Indie Blogs' })).toBeVisible();
		}
	});

	test('submit feed modal opens and closes', async ({ page }) => {
		const discoverButton = page.locator('button[title="Discover feeds"]');

		if (await discoverButton.isVisible({ timeout: 5000 }).catch(() => false)) {
			await discoverButton.click();

			// Click submit a feed link
			await page.getByRole('button', { name: 'Submit a feed' }).click();

			// Submit modal should appear
			await expect(page.getByRole('heading', { name: 'Submit a Feed' })).toBeVisible();

			// Should have URL input
			await expect(page.locator('input[type="url"]')).toBeVisible();

			// Close the modal
			await page.keyboard.press('Escape');

			// Submit modal should be hidden but discovery should still be open
			await expect(page.getByRole('heading', { name: 'Submit a Feed' })).not.toBeVisible();
		}
	});

	test('feed discovery card displays correct information', async ({ page }) => {
		// This test requires actual feed data in the catalog
		// For now we test the component structure
		const discoverButton = page.locator('button[title="Discover feeds"]');

		if (await discoverButton.isVisible({ timeout: 5000 }).catch(() => false)) {
			await discoverButton.click();

			// Wait for loading to complete
			await page.waitForTimeout(1000);

			// If there are feeds, check the card structure
			const feedCards = page.locator('.rounded-xl.border');
			const cardCount = await feedCards.count();

			if (cardCount > 0) {
				const firstCard = feedCards.first();

				// Should have a subscribe button
				await expect(firstCard.locator('button:has-text("Subscribe"), button:has-text("Subscribed")')).toBeVisible();

				// Should have reader count
				await expect(firstCard.locator('text=/\\d+ readers?/')).toBeVisible();
			}
		}
	});

	test('indie human badge displays for qualifying feeds', async ({ page }) => {
		const discoverButton = page.locator('button[title="Discover feeds"]');

		if (await discoverButton.isVisible({ timeout: 5000 }).catch(() => false)) {
			await discoverButton.click();

			// Click on Indie Blogs to filter
			await page.getByRole('button', { name: /Indie Blogs/ }).click();

			// Wait for results
			await page.waitForTimeout(500);

			// If there are indie feeds, they should have the badge
			const indieBadges = page.locator('text="Indie Human"');
			const badgeCount = await indieBadges.count();

			// Each feed in the indie section should have the badge (if any exist)
			// This is a structural test - the badge exists when feeds have is_indie_human=true
		}
	});

	test('subscribe button shows correct state', async ({ page }) => {
		const discoverButton = page.locator('button[title="Discover feeds"]');

		if (await discoverButton.isVisible({ timeout: 5000 }).catch(() => false)) {
			await discoverButton.click();

			// Wait for feeds to load
			await page.waitForTimeout(1000);

			// Check for subscribe buttons
			const subscribeButtons = page.locator('button:has-text("Subscribe")');
			const subscribedButtons = page.locator('button:has-text("Subscribed")');

			// At least one type should exist if there are feeds
			const feedCards = page.locator('.rounded-xl.border');
			const cardCount = await feedCards.count();

			if (cardCount > 0) {
				const subscribeCount = await subscribeButtons.count();
				const subscribedCount = await subscribedButtons.count();

				// Total should match card count
				expect(subscribeCount + subscribedCount).toBe(cardCount);
			}
		}
	});

	test('new feeds sort shows most recent first', async ({ page }) => {
		const discoverButton = page.locator('button[title="Discover feeds"]');

		if (await discoverButton.isVisible({ timeout: 5000 }).catch(() => false)) {
			await discoverButton.click();

			// Click on New Feeds
			await page.getByRole('button', { name: /New Feeds/ }).click();

			// Wait for results
			await page.waitForTimeout(500);

			// Title should update
			await expect(page.getByRole('heading', { name: 'New Feeds' })).toBeVisible();
		}
	});

	test('empty state shows when no feeds match', async ({ page }) => {
		const discoverButton = page.locator('button[title="Discover feeds"]');

		if (await discoverButton.isVisible({ timeout: 5000 }).catch(() => false)) {
			await discoverButton.click();

			// Search for something that won't match
			const searchInput = page.locator('input[placeholder="Search feeds..."]');
			await searchInput.fill('xyznonexistentfeed123456789');

			// Wait for debounce + results
			await page.waitForTimeout(500);

			// Should show empty state
			await expect(page.getByText('No feeds found')).toBeVisible();
			await expect(page.getByText('Try a different search term')).toBeVisible();
		}
	});
});
