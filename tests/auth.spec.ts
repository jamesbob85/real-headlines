import { test, expect } from '@playwright/test';

test.describe('Authentication', () => {
	// Run auth tests serially to avoid route interception issues
	test.describe.configure({ mode: 'serial' });
	test('should show login page when not authenticated', async ({ page }) => {
		await page.goto('/');

		// Should redirect to login - wait for navigation
		await page.waitForURL(/\/auth\/login/, { timeout: 10000 });

		// Should show login form
		await expect(page.getByRole('heading', { name: 'Real Headlines' })).toBeVisible();
		await expect(page.getByPlaceholder('you@example.com')).toBeVisible();
		await expect(page.getByRole('button', { name: 'Send magic link' })).toBeVisible();
	});

	test('should show email input field', async ({ page }) => {
		await page.goto('/auth/login');

		const emailInput = page.getByPlaceholder('you@example.com');
		await expect(emailInput).toBeVisible();
		await expect(emailInput).toHaveAttribute('type', 'email');
	});

	test('should show submit button', async ({ page }) => {
		await page.goto('/auth/login');

		const submitButton = page.getByRole('button', { name: 'Send magic link' });
		await expect(submitButton).toBeVisible();
		await expect(submitButton).toBeEnabled();
	});

	test('should show loading state when submitting', async ({ page }) => {
		// Mock Supabase auth endpoint to delay response
		await page.route('**/fknsifjvinyccdvadisx.supabase.co/**', async (route) => {
			if (route.request().url().includes('/auth/')) {
				await new Promise(resolve => setTimeout(resolve, 3000));
				await route.fulfill({ status: 200, json: {} });
			} else {
				await route.continue();
			}
		});

		await page.goto('/auth/login');
		await page.waitForLoadState('networkidle');

		await page.getByPlaceholder('you@example.com').fill('test@example.com');
		await page.getByRole('button', { name: 'Send magic link' }).click();

		// Button text should change to "Sending..." while loading
		await expect(page.getByText('Sending...')).toBeVisible({ timeout: 2000 });
	});

	test('should display success message after sending magic link', async ({ page }) => {
		// Must set up route before page.goto()
		await page.route('**/fknsifjvinyccdvadisx.supabase.co/**', async (route) => {
			if (route.request().url().includes('/auth/')) {
				await route.fulfill({ status: 200, json: {} });
			} else {
				await route.continue();
			}
		});

		await page.goto('/auth/login');
		await page.waitForLoadState('networkidle');

		await page.getByPlaceholder('you@example.com').fill('test@example.com');
		await page.getByRole('button', { name: 'Send magic link' }).click();

		// Should show success message
		await expect(page.getByText('Check your email for the login link!')).toBeVisible({ timeout: 10000 });
	});

	test('should show descriptive text about magic links', async ({ page }) => {
		await page.goto('/auth/login');

		await expect(page.getByText("No password needed")).toBeVisible();
	});

	test('should show app tagline', async ({ page }) => {
		await page.goto('/auth/login');

		await expect(page.getByText('RSS reader that cuts through the clickbait')).toBeVisible();
	});
});
