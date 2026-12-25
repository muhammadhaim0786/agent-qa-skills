---
name: ci-failure-explainer
description: Use when a CI job fails and the log is long or unclear. This skill separates signal from noise, classifies the failure, and ends with the one next action that matters most.
---

# CI Failure Explainer

Read the CI log like a diagnostician. Find the first real failure, classify it, and give the owner one clear next action.

## Output contract

Your explanation must contain:

1. The failing job and step.
2. The first meaningful error.
3. A classification.
4. The evidence for that classification.
5. The one next action.

Do not dump the whole log back at the reader.

## Workflow

1. Identify the job context:
   - Workflow name.
   - Job and step that failed.
   - Branch and commit.
   - Whether the same job passed on another branch or commit.
2. Find the first real error.
   - Scroll from the first failure forward, not from the final summary backward only.
   - Ignore cascading errors after the first root error.
   - Treat exit codes without messages as a signal to inspect the step before them.
3. Separate signal from noise:
   - Signal: failing test names, assertion diffs, compiler errors, stack traces, HTTP status codes, migration errors.
   - Noise: deprecation warnings, retry banners, cache messages, progress spinners, unrelated warnings that also appear in green runs.
4. Compare with a passing run when available.
   - What changed in dependencies, environment, test order, or code?
   - Did the same warning exist when the job passed?
5. Classify the failure using the classes below.
6. State confidence: high, medium, or low, with the reason.
7. Give one next action. Make it the action that produces the most new information or unblocks the most work.

## Classifications

### Real regression

Evidence:

- A test fails on behavior changed in the branch.
- The same test passes on the base branch.
- Assertion shows expected behavior from the requirement and actual behavior from the new code.

Next action pattern: Fix the changed behavior or update the requirement and test together, with a named owner.

### Flaky test

Evidence:

- The test passes on rerun without code change.
- Failure involves timing, ordering, shared data, or external services.
- History shows intermittent failures on unrelated branches.

Next action pattern: Open or update a flake investigation with the log, trace, and failure rate. Do not silently rerun until green.

### Environment failure

Evidence:

- Missing tool, wrong runtime version, unavailable service, expired credential, disk or memory limit.
- Failure happens before tests start or during setup.
- Same failure appears across unrelated branches at the same time.

Next action pattern: Fix the runner, image, secret, or service dependency, then rerun the job.

### Dependency failure

Evidence:

- Install step fails.
- A package version changed and imports, types, or builds break.
- Lockfile and manifest disagree.

Next action pattern: Pin, update, or repair the dependency change, and run the smallest build or test command that proves it.

### Test or fixture defect

Evidence:

- Test setup fails before the product code runs.
- Seed data is missing or duplicated.
- Assertion checks the wrong value or an outdated expectation.

Next action pattern: Fix the test or fixture, and explain why the product behavior is still correct.

### Unknown

Use this only when evidence is thin.

Next action pattern: Name the exact extra evidence needed, such as a rerun of one job, a trace file, or a comparison against the base branch.

## Explanation template

```markdown
CI failure: <workflow / job / step>
First real error: <short error or failing test>
Classification: Real regression / Flaky test / Environment / Dependency / Test defect / Unknown
Confidence: High / Medium / Low
Evidence:
- <fact from the log>
- <comparison or history fact>
- <why later errors are downstream noise>
One next action: <single concrete action>
```

## Example

```markdown
CI failure: Tests / Playwright / Run e2e tests
First real error: checkout.spec.ts, "user can pay with saved card", expected confirmation text to be visible, received hidden element
Classification: Real regression
Confidence: High
Evidence:
- The same test passed on main at commit a91c2.
- The branch changes the payment confirmation component.
- Later failures are retries of the same test, not separate defects.
One next action: Inspect the confirmation component change and restore the visible success state after payment, then rerun checkout.spec.ts.
```

## Noise rules

- A warning is not the cause unless the job treats warnings as errors.
- A timeout at the end often means an earlier step hung. Find the hang point.
- A failed artifact upload after tests pass is not a test failure.
- A rerun that passes does not erase the first failure. Classify it.

## Finish rule

End with one next action only. If two actions seem equal, choose the one that distinguishes product defect from test or environment defect fastest.
