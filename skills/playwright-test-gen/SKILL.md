---
name: playwright-test-gen
description: Use when generating or improving Playwright tests in TypeScript. This skill enforces Page Object Model structure, resilient locators, real assertions, proper waiting, and isolated test data.
---

# Playwright Test Generation

Generate Playwright tests that a senior QA engineer would accept in review: readable, stable, behavior-focused, and safe to run in parallel.

## Rules

1. Use TypeScript and Playwright Test APIs.
2. Prefer Page Object Model for repeated flows and page structure.
3. Keep test files focused on user behavior, not implementation details.
4. Use `getByRole`, `getByLabel`, `getByPlaceholder`, `getByText`, and `getByTestId` before CSS selectors.
5. Do not use XPath.
6. Do not use brittle CSS chains such as `div:nth-child(3) > button`.
7. Do not use `page.waitForTimeout`. Wait for a concrete state instead.
8. Assert visible outcomes, URLs, text, counts, disabled states, API effects, or persisted data.
9. Avoid asserting only that an element exists when the requirement is about behavior.
10. Isolate test data. A test must create, seed, mock, or clean up what it needs.
11. Do not depend on test order.
12. Do not share mutable accounts, carts, records, or files between tests unless the project already has a safe fixture for that purpose.

## Workflow

1. Read the requirement and name the user goal in plain language.
2. Identify the critical path and the highest-risk negative case.
3. Inspect existing test structure before writing:
   - `playwright.config.ts`
   - existing page objects
   - fixtures
   - naming conventions
   - test data helpers
4. Decide the layer:
   - Page object for locators and reusable actions.
   - Fixture for setup that several tests need.
   - Test file for scenario flow and assertions.
5. Write the smallest useful test set:
   - One happy path.
   - One validation or negative path when input matters.
   - One permission, empty-state, or boundary case when risk justifies it.
6. Use web-first assertions such as `await expect(locator).toBeVisible()`.
7. Let Playwright auto-wait through actions and assertions. Add explicit waits only for specific conditions.
8. Run the new tests locally or in the narrowest available command.
9. Report which scenarios were covered and which were intentionally left out.

## Locator strategy

Use this order:

1. `getByRole` with accessible name.
2. `getByLabel` for form fields.
3. `getByPlaceholder` when the placeholder is stable and user-facing.
4. `getByText` for visible copy that is unique enough.
5. `getByTestId` when the UI has no reliable accessible hook.
6. A scoped CSS selector only when no better option exists, with a short comment explaining why.

Scope locators to a container when text repeats:

```ts
const card = page.getByTestId('plan-card-pro');
await expect(card.getByRole('button', { name: 'Upgrade' })).toBeVisible();
```

## Waiting rules

Good waits:

```ts
await expect(page.getByText('Invoice paid')).toBeVisible();
await page.waitForURL(/\/dashboard/);
await expect(saveButton).toBeEnabled();
await responsePromise; // when waiting for a specific API response is the real condition
```

Bad waits:

```ts
await page.waitForTimeout(3000);
await page.waitForLoadState('networkidle'); // use sparingly, many apps keep connections open
```

If a flow is slow, find the state that proves readiness. Do not add sleep to hide a race.

## Page Object Model pattern

```ts
import { expect, type Locator, type Page } from '@playwright/test';

export class LoginPage {
  readonly emailInput: Locator;
  readonly passwordInput: Locator;
  readonly signInButton: Locator;

  constructor(private readonly page: Page) {
    this.emailInput = page.getByLabel('Email');
    this.passwordInput = page.getByLabel('Password');
    this.signInButton = page.getByRole('button', { name: 'Sign in' });
  }

  async goto() {
    await this.page.goto('/login');
  }

  async login(email: string, password: string) {
    await this.emailInput.fill(email);
    await this.passwordInput.fill(password);
    await this.signInButton.click();
    await expect(this.page).toHaveURL(/\/dashboard/);
  }
}
```

Keep page objects free of scenario-specific assertions unless the assertion is part of the reusable action contract.

## Test pattern

```ts
import { test, expect } from '@playwright/test';
import { LoginPage } from '../pages/LoginPage';

test('user can sign in with valid credentials', async ({ page }) => {
  const loginPage = new LoginPage(page);

  await loginPage.goto();
  await loginPage.login('qa@example.com', process.env.QA_USER_PASSWORD!);

  await expect(page.getByRole('heading', { name: 'Dashboard' })).toBeVisible();
});
```

## Review checklist

Before finishing, confirm:

- No XPath.
- No `waitForTimeout`.
- No hard-coded production credentials.
- No test depends on another test.
- Assertions prove the requirement.
- Locators would survive a harmless layout change.
- Test names describe behavior, not implementation.
- New data created by the test is unique or cleaned up.
