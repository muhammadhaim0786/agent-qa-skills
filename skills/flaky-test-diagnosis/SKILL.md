---
name: flaky-test-diagnosis
description: Use when a test passes and fails without a clear code change, or when CI shows intermittent failures. This skill classifies the flake by root cause, gathers evidence, and prevents retry-only fixes.
---

# Flaky Test Diagnosis

Treat a flaky test as a defect in the test, the product, the data, or the environment. Do not call it fixed because it passed once.

## Prime rule

Never just retry and call it fixed.

A retry can prove intermittence. It cannot prove root cause.

## First response

1. Preserve evidence before rerunning:
   - Test name and file.
   - CI job, commit SHA, branch, and run URL if available.
   - Failure message and stack trace.
   - Screenshot, video, trace, network log, or console output.
   - Start time, duration, worker, browser, and environment.
2. State the symptom in one sentence.
   - Example: "Checkout test fails about 1 in 5 runs when the payment button stays disabled after card entry."
3. Check whether the same failure happened on other branches or commits.
4. Run the single test in isolation when practical.
5. Run it repeatedly only to measure failure rate, not to declare victory.

## Classification

Classify the flake into one primary class. Pick the class that best explains the evidence.

### Timing

Signals: failure disappears with longer waits, element appears after assertion, animation or async rendering is involved, failure rises under CPU load.

Fixes: wait for the exact UI or network condition, use web-first assertions, control animation when supported, avoid fixed sleeps.

### Race condition

Signals: two async operations can finish in either order, test clicks before loading finishes, background jobs update the same record, failure message changes between runs.

Fixes: wait for the operation that gates the next step, mock or control clocks and queues, make the product expose a stable ready state when appropriate.

### Shared state

Signals: test passes alone and fails in the full suite, data from another test changes counts or permissions, a fixed user or record is reused.

Fixes: create unique data per test, clean up or isolate by tenant or user, remove hidden dependencies on seed order.

### Order dependence

Signals: failure depends on prior tests, global setup leaves cookies, storage, rows, or flags behind, parallel workers make it more likely.

Fixes: reset state in fixtures, avoid leaked browser context state, make setup explicit inside the test or fixture.

### Environment

Signals: failure happens only in CI, one region, one browser, or one machine class; fonts, viewport, timezone, locale, latency, or service versions differ.

Fixes: pin the relevant environment setting, record the environment in the report, align CI and local configuration where practical.

### Network or external service

Signals: third-party API timeouts, sandbox data changes outside the test, rate limits, expired tokens, unstable test accounts.

Fixes: mock the external boundary for most flows, keep a small number of true end-to-end smoke tests for live integrations, add contract checks instead of fragile full flows.

## Evidence to collect

Collect enough evidence for another engineer to agree with your classification:

- Failure rate: "3 failures in 20 runs on CI, 0 in 10 isolated local runs."
- Exact assertion that failed.
- State immediately before failure.
- Whether product behavior was wrong or the test expectation was premature.
- Recent changes to the test, product code, fixtures, CI image, or dependencies.

## Fix workflow

1. Write down the suspected class and the evidence for it.
2. Make the smallest change that addresses that class.
3. Run the test repeatedly enough to gain confidence.
4. Run the affected suite or shard.
5. If the failure is product behavior, write or link a bug report instead of weakening the test.
6. If the failure is test design, fix the test without changing the requirement it protects.

## Quarantine protocol

Quarantine only when all of these are true:

- The flake blocks unrelated work.
- The root cause is not yet known.
- An owner and tracking issue exist.
- The quarantined test still runs somewhere visible, such as a nightly job.
- There is an expiry date or review date.

```markdown
Quarantined: <test name>
Reason: Intermittent failure, root cause not confirmed
Evidence: <CI links, failure rate, logs>
Owner: <person or team>
Review by: <date>
Still runs in: <nightly job or manual command>
```

## Completion standard

You may call a flake fixed only when you can say:

- The root-cause class.
- The evidence that supports it.
- The exact change made.
- The repeat run count and result.
- Any remaining uncertainty.

Example:

```markdown
Classification: Timing
Evidence: The test asserted the toast text before the save request completed. Trace shows the POST returned 400 ms after the assertion in failed runs.
Fix: Wait for the POST response and the success toast before asserting the table row.
Validation: 30 consecutive local runs passed. CI shard passed twice.
Remaining risk: The save endpoint is slow under load, but the test now waits for the real completion signal.
```
