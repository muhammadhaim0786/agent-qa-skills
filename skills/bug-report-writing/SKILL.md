---
name: bug-report-writing
description: Use when turning a vague failure, support complaint, or test failure into a reproducible bug report. This skill enforces a clear title, exact steps, expected versus actual behavior, evidence, and severity reasoning.
---

# Bug Report Writing

Write a bug report that another engineer can reproduce without follow-up questions. If it cannot be reproduced, it will be debated instead of fixed.

## Title formula

Use this pattern:

```text
[Area] <observable failure> when <condition>
```

Good titles:

- `[Checkout] Pay button stays disabled after valid card entry`
- `[Reports] CSV export returns 500 for invoices without a tax record`
- `[Auth] Admin session remains active after password reset`

Weak titles: `Checkout broken`, `Bug in reports`, `Urgent issue please check`.

## Required sections

Every report needs:

1. Summary.
2. Environment.
3. Preconditions.
4. Steps to reproduce.
5. Expected result.
6. Actual result.
7. Frequency.
8. Evidence.
9. Impact.
10. Severity and priority reasoning.

## Workflow

1. Reproduce the issue yourself when possible.
2. Reduce the steps to the smallest set that still fails.
3. Record exact data values that matter: IDs, amounts, dates, roles, flags.
4. Separate facts from guesses.
5. Attach or quote evidence: logs, screenshots, request and response pairs, test output.
6. State user impact in concrete terms.
7. Assign severity from impact and frequency, not from frustration.

## Steps to reproduce

Write steps as actions a tester can follow:

```markdown
Preconditions:
- Logged in as a workspace admin.
- Invoice INV-1042 exists with tax set to 0.

Steps:
1. Open Invoices.
2. Select INV-1042.
3. Click Export CSV.

Expected:
- A CSV file downloads with one row for INV-1042.

Actual:
- The request returns HTTP 500 and no file downloads.

Frequency:
- 5 of 5 attempts on staging.
```

## Expected versus actual

Expected describes promised behavior. Actual describes observed behavior.

Good:

```text
Expected: The order total is 9,500 after a 5 percent discount on 10,000.
Actual: The order total is 10,000 and the discount row is missing.
```

Weak: Expected "it should work", actual "it does not work".

## Environment

Include what changes the result:

- App version, release, branch, or commit.
- Browser and version for UI bugs.
- Device or OS when relevant.
- Environment: production, staging, local, CI.
- Account role, tenant type, feature flags.
- API base URL or region when relevant.

Do not paste secrets, tokens, passwords, or personal data into the report.

## Evidence standards

Strong evidence:

- Failing test name and assertion output.
- Request and response pair with secrets removed.
- Log lines with timestamps and correlation ID.
- Screenshot or short recording showing state before and after.
- Console errors for browser issues.

## Severity reasoning

- **Critical**: Data loss, security exposure, payment error, or core flow down for many users, with no workaround.
- **High**: Core flow broken for a meaningful group, or frequent failure with a painful workaround.
- **Medium**: Feature is impaired, but users can complete the goal another way.
- **Low**: Cosmetic issue, rare edge case, or minor copy or alignment problem.

Example:

```text
Severity: High. Every invoice without a tax record fails export, and finance uses export to close the month. A workaround exists by adding a dummy tax record, but it changes invoice data, so it is not safe.
```

## Compact report template

```markdown
Title: [Area] <observable failure> when <condition>
Summary: <one or two sentences>
Environment: <version, browser or client, role, flags>
Preconditions: <setup>
Steps to reproduce: 1. <step> 2. <step>
Expected: <result>
Actual: <result>
Frequency: <always, intermittent with rate, or once with evidence>
Evidence: <log, test, screenshot, request and response>
Impact: <who is affected and how>
Severity: <level and reasoning>
Workaround: <workaround or "None known">
Regression: <first bad version if known, otherwise "Not confirmed">
```

Vague input such as `Payments are broken sometimes` becomes clear only after reproduction identifies the area, exact flow, trigger condition, and visible failure.

## Finish checklist

- A stranger can reproduce it from the steps alone.
- Expected and actual are both specific.
- Evidence is attached or quoted.
- Secrets and personal data are removed.
- Severity has reasoning, not just a label.
