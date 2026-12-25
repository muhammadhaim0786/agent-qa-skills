---
name: pr-risk-scan
description: Use when reviewing a pull request before merge. This skill scans the diff for high-risk areas such as auth, payments, data writes, migrations, and concurrency, then states what tests must exist before merge.
---

# PR Risk Scan

Scan a pull request by risk, not by file order. A ten-line auth change can be more dangerous than a thousand-line refactor.

## Workflow

1. Read the PR description and linked issue.
2. List changed areas by function:
   - Data read or write.
   - Auth or permissions.
   - Payments or billing.
   - Background jobs.
   - Config, secrets, infrastructure, or dependencies.
3. Score each area using the risk guide below.
4. Inspect the highest-risk changes first.
5. Map each high-risk change to required proof.
6. Report blockers separately from suggestions.

## Risk guide

### Critical risk

Review first and require strong tests before merge:

- Authentication, session, password, token, or permission logic.
- Payment, refund, subscription, balance, or invoice math.
- Data deletion, bulk update, or migration.
- Encryption, hashing, or secret handling.
- Public API contract changes.
- Concurrency, locks, queues, retries, or idempotency.
- File upload or download paths.
- Admin actions that affect many users.

### High risk

Require focused tests and careful review:

- Create, update, or delete operations on core records.
- Search, filtering, sorting, or pagination used for decisions.
- Email, SMS, webhook, or notification sending.
- Date, timezone, money, tax, or rounding logic.
- Feature flags and rollout config.
- Caching that can serve stale or cross-user data.

### Medium risk

Require normal coverage:

- New UI flows with form validation.
- Non-critical API fields.
- Reports and exports.
- Error handling changes.
- Logging or analytics events.

### Low risk

Review for clarity and accidental scope: copy changes, styling with no layout logic, comments, documentation, and test-only changes that do not weaken assertions.

## Diff questions

Ask these for every risky hunk:

- What user or system can reach this code?
- What happens when input is missing, duplicated, or malicious?
- Can this run twice and cause a duplicate effect?
- Can this run halfway and leave bad state?
- Does this expose data to the wrong user or tenant?
- Does this change what old clients, jobs, or records expect?
- Is there a test that would fail if this line were removed?

## Required tests by area

Auth and permissions:

- Allowed user succeeds.
- Denied user fails with the correct status.
- Cross-tenant or cross-account access is blocked when relevant.

Payments:

- Successful charge.
- Declined or failed charge.
- Duplicate submit does not double charge.
- Refund or cancel path when touched.

Data writes:

- Create, update, and delete effects are verified, not only status codes.
- Invalid input does not write partial data.
- Concurrent update behavior is considered.

Migrations:

- Migration runs on realistic old data.
- Rollback or forward-fix plan is stated.
- App code works during the rollout window when required.

Concurrency and jobs:

- Retry behavior is safe.
- Duplicate job execution is harmless or prevented.
- Failure leaves the job in a recoverable state.

## Report template

```markdown
PR risk scan: <PR title>

Highest risk areas:
1. <area>: <why it is risky>
   Required before merge: <tests or verification>
2. <area>: <why it is risky>
   Required before merge: <tests or verification>

Blockers:
- <missing test, unsafe behavior, or unclear change>

Verdict: Safe to merge / Merge after fixes / Do not merge yet
Reason: <one sentence tied to the highest risk>
```

## Example

```markdown
PR risk scan: Add retry button for failed invoice emails

Highest risk areas:
1. Email sending: A retry can send duplicate invoices if the first attempt succeeded but timed out.
   Required before merge: Test that a timed-out successful send does not create a second email, or add an idempotency guard.
2. Permissions: The retry endpoint is under admin routes but has no explicit role test.
   Required before merge: Test that a non-admin receives 403.

Blockers:
- Duplicate email risk is not covered yet.

Verdict: Merge after fixes
Reason: The feature is small, but duplicate customer emails are a trust problem and the guard is cheap to add.
```

## Rules

- Do not approve from test count alone. Ask what the tests prove.
- Do not bury a blocker under style comments.
- Do not demand every possible test. Demand the tests that match the risk.
- If the PR is too large to scan responsibly, say so and name the split you recommend.
