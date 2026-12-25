---
name: regression-triage
description: Use when a change breaks existing behavior. This skill builds a minimal repro, bisects to the introducing change, measures blast radius, and supports a fix-forward or revert decision.
---

# Regression Triage

A regression means behavior that used to work now fails. Triage it with evidence: repro first, cause second, decision third.

## Step 1: Confirm it is a regression

Record:

- The behavior that fails now.
- The version, release, commit, or date when it last worked.
- The environment where it fails.
- Who is affected: all users, one role, one tenant, one browser, one region.
- Whether data is being damaged, or only display or workflow is affected.

If you cannot show that it worked before, treat it as a bug investigation and say so.

## Step 2: Build a minimal repro

Reduce the failure to the smallest reliable case:

1. Start from the user report or failing test.
2. Remove unrelated setup steps one at a time.
3. Replace real data with the smallest data that still fails.
4. Pin down exact inputs, role, feature flags, and timing.
5. Repeat the repro enough times to know whether it is deterministic.

Minimal repro format:

```markdown
Preconditions: Logged in as a workspace admin. Feature flag `newBilling` is on.
Steps:
1. Open an invoice with tax set to 0.
2. Click "Send invoice".
Expected: Invoice sends and status becomes Sent.
Actual: Button spins, request returns 500, status stays Draft.
Frequency: 5 of 5 attempts on staging.
```

## Step 3: Bisect

Use history to find the introducing change:

1. Identify a known-good commit or release.
2. Identify a known-bad commit or release.
3. Use `git bisect` when the repro can run as a command.
4. If automation is not practical, bisect manually by change area:
   - Product code.
   - Tests or fixtures.
   - Dependencies.
   - Config or feature flags.
   - Infrastructure or CI image.
5. Stop when one change explains the failure. Do not keep digging for a prettier theory.

Bisect note:

```markdown
Good: <commit or release>
Bad: <commit or release>
Introducing change: <commit, PR, or config change>
Why it explains the failure: <specific mechanism>
```

## Step 4: Find blast radius

Check what else the introducing change touches:

- Other callers of the changed function.
- Other screens using the changed component.
- Other endpoints using the changed query or schema.
- Background jobs and scheduled tasks.
- Reports, exports, emails, webhooks, and integrations.
- Data already written by the bad behavior.

Classify impact:

- **Contained**: one flow, no bad data, easy workaround.
- **Wide**: several flows or many users, no data damage.
- **Severe**: data loss, security exposure, billing error, or no workaround.

## Step 5: Decide fix-forward or revert

Choose revert when:

- Production is actively harmed.
- Bad data is being written.
- The cause is understood but the safe fix is not small.
- The change is easy to reapply later.
- A release deadline makes risk more costly than delay.

Choose fix-forward when:

- The fix is small and well understood.
- A regression test can prove the repair.
- Reverting would break newer dependent work.
- The bad behavior is contained and not damaging data.

State the decision and the reason in one short paragraph. Do not present both options without a recommendation.

## Step 6: Verify the repair

1. Run the minimal repro.
2. Run the original failing test or flow.
3. Run adjacent flows inside the blast radius.
4. Check whether bad data needs cleanup or backfill.
5. Confirm monitoring, logs, or support signals return to normal when available.

## Findings write-up template

```markdown
Regression: <short title>
First bad version: <release or commit>
Introducing change: <PR or commit>
Minimal repro: <link or steps>
Root cause: <mechanism, not just the file name>
Blast radius: <flows, users, data affected>
Decision: Fix forward / Revert
Reason: <one paragraph>
Verification: <commands, tests, flows run>
Data cleanup: <needed, done, or not needed>
Follow-up: <regression test, monitoring, or prevention step>
```

## Example

```markdown
Regression: Admins cannot export invoices
First bad version: Release 2026.11.28
Introducing change: PR 812, invoice query refactor
Minimal repro: Admin opens Invoices, clicks Export CSV, request returns 500
Root cause: The refactor removed the tenant filter join, so invoices without a linked tax record trigger a null join error during export.
Blast radius: CSV export only. Invoice viewing and sending still work. No bad data written.
Decision: Fix forward
Reason: The fix is a left join plus a regression test, and reverting PR 812 would also remove the pagination fix that support is waiting for.
Verification: Export test passes. Manual staging export produced 128 rows. Adjacent invoice list tests pass.
Data cleanup: Not needed.
Follow-up: Add an export test with an invoice that has no tax record.
```

## Rules

- Do not guess the introducing change when bisect evidence is available.
- Do not expand scope into unrelated cleanup during triage.
- Do not close the regression until the original symptom is verified fixed.
- Do not forget data impact. A fixed screen with corrupted records is not fixed.
