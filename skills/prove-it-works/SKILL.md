---
name: prove-it-works
description: Use before claiming any coding task is complete. This skill forces a verification protocol: reproduce first, run the real behavior, capture evidence, and state clearly what was not verified.
---

# Prove It Works

Use this protocol before you say a task is done, fixed, passing, or ready.

## Hard rules

1. Do not claim success from reading code alone.
2. Do not claim a bug is fixed unless you reproduced it first or found a failing test that proves it existed.
3. Do not treat a build pass as behavior proof when the task changes user-visible behavior.
4. Do not hide skipped checks. Name every important check you did not run.
5. Do not say "should work". Either show evidence or mark the item unverified.
6. Do not rely on a screenshot, log line, or test name unless it maps to the requirement.
7. Do not finish after the first green run when the change touches shared state, timing, auth, payments, or data writes.
8. If evidence conflicts with your expectation, stop and investigate before reporting.

## Protocol

1. Restate the task in one sentence: what behavior must be true when you finish?
2. Identify the proof surface:
   - Unit test for pure logic.
   - Integration test for service boundaries.
   - Playwright or browser flow for UI behavior.
   - API request for endpoint behavior.
   - CLI command for scripts and tooling.
   - Manual run only when automation is not practical, and say why.
3. Reproduce the original problem when the task is a bug fix.
   - Record the exact command, input, route, or steps.
   - Capture the failing output before changing code when possible.
   - If you cannot reproduce it, say that plainly and lower your confidence.
4. Make the smallest change that addresses the reproduced behavior.
5. Run the changed behavior directly.
   - Use the same input that failed before.
   - Add at least one nearby edge case when the fix touches validation, parsing, money, dates, auth, or permissions.
6. Run the relevant automated checks.
   - Start with the narrowest test file or command.
   - Broaden to the package or app test suite when the change crosses modules.
   - Run lint, typecheck, or build only as supporting evidence, not as the main proof.
7. Inspect evidence like a skeptic.
   - Did the command actually run the code you changed?
   - Did the test assert the behavior, or only assert that no error was thrown?
   - Did the UI show the expected state after the action completed?
   - Did the API return the expected status, body shape, and side effect?
8. Check for collateral damage.
   - Search for callers of changed functions.
   - Run tests for adjacent flows that share the same data or component.
   - Review the diff for accidental debug code, skipped tests, or weakened assertions.
9. Write the completion report using the template below.

## Evidence standards

Good evidence:

- `npm test -- checkout.spec.ts` passed, including the new declined-card case.
- `POST /api/orders` returned `201` and created order `ord_123` with total `4200`.
- Playwright flow reached the confirmation page and showed order number text.
- The original failing command now exits `0` with the expected summary line.

Weak evidence:

- "The code looks right."
- "The build passed" for a runtime behavior change.
- "The test suite passed" without naming which tests cover the change.
- "I updated the snapshot" without explaining why the new output is correct.

## Completion report template

```markdown
Status: Done / Partially done / Blocked

What changed:
- <file or behavior changed>

Proof:
- Reproduced: <original failing command, test, route, or steps>
- Verified: <command or flow run after the change>
- Evidence: <key output, status code, assertion, or visible result>
- Regression checks: <adjacent tests or flows run>

Not verified:
- <anything important that was not run, with the reason>

Risks or follow-ups:
- <remaining risk, or "None known">
```

## Example

Task: Fix a bug where coupon codes with lowercase letters were rejected.

Correct completion claim:

```markdown
Status: Done

What changed:
- Normalized coupon input in `applyCoupon` before lookup.

Proof:
- Reproduced: Unit test with coupon `save10` failed with "Coupon not found".
- Verified: The same test now passes, and `checkout.spec.ts` passes with uppercase, lowercase, and mixed-case coupons.
- Evidence: `npm test -- coupon.spec.ts checkout.spec.ts` passed, 18 tests total.
- Regression checks: Empty coupon and expired coupon cases still return the expected errors.

Not verified:
- Live payment provider behavior, because this change only affects coupon lookup before payment.

Risks or follow-ups:
- None known.
```

## Stop conditions

Stop and report a blocker when:

- The environment cannot run the changed behavior.
- Credentials, seed data, or services required for proof are missing.
- The only available proof would require production access.
- A required test fails for reasons you cannot explain.

When blocked, still report what you verified and what remains unknown.
