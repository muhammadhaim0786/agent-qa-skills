---
name: self-review-checklist
description: Use before opening or updating a pull request. This skill makes the agent read its own diff like a reviewer, checking edge cases, error handling, security smells, and missing tests.
---

# Self-Review Checklist

Review your own diff before asking a human to review it. Read the change as if another engineer wrote it and your job is to find the problem before production does.

## Setup

1. Get the full diff, not just the files you remember editing.
2. Read the requirement or issue again.
3. Separate the diff into:
   - Intentional behavior changes.
   - Refactors.
   - Generated files.
   - Config or dependency changes.
   - Accidental changes.
4. Remove accidental changes before continuing.

## Review pass 1: requirement fit

Check:

- Does the diff solve the stated problem?
- Does it solve only the stated problem, or did scope creep in?
- Are acceptance criteria covered one by one?
- Did you change behavior that the issue did not ask for?
- Are defaults, copy, and error messages consistent with the product language?

If a requirement is ambiguous, name the interpretation you chose.

## Review pass 2: edge cases

Walk the changed code with these inputs:

- Null or undefined.
- Empty string.
- Empty array or object.
- Zero.
- Negative number.
- Maximum realistic value.
- Very long text.
- Unicode, emoji, and right-to-left text when user input is involved.
- Duplicate submission or double click.
- Slow network.
- Failed network request.
- Missing permission.
- Expired session or token.
- Old data created before this change.

For each relevant case, decide: handled, tested, not applicable, or still risky.

## Review pass 3: error handling

Check:

- Errors are caught at the right boundary.
- Users see a useful message, not a stack trace or silent failure.
- Logs contain enough context to debug, without secrets.
- Retries cannot duplicate writes, charges, emails, or messages.
- Partial failure leaves data in a safe state.
- Timeouts do not leave the UI or job running forever.
- Cleanup runs when setup fails halfway.

## Review pass 4: security smells

Stop and inspect closely when the diff touches:

- Authentication or session handling.
- Authorization checks.
- Passwords, tokens, API keys, or secrets.
- User input rendered as HTML.
- SQL, shell commands, file paths, or URLs built from input.
- File upload, download, or deletion.
- Payment, billing, refund, or balance logic.
- Admin-only actions.
- Public endpoints that used to be private.

Rules:

- Never log secrets.
- Never trust client-side checks as the only authorization.
- Never add a broad permission to fix a narrow bug.
- Never disable a security check to make a test pass.

## Review pass 5: data and compatibility

Check:

- Database writes are intentional and scoped.
- Migrations are reversible or have a stated rollout plan.
- Old clients can still read new responses.
- New code can still read old records.
- Nullability changes match real stored data.
- Sorting, filtering, and pagination behavior did not change silently.

## Review pass 6: tests

Check:

- New behavior has a test that would fail without the change.
- Bug fixes include a regression test or a clear reason one is not practical.
- Tests assert outcomes, not only mocks.
- No test was skipped, deleted, or weakened without explanation.
- Flaky patterns did not enter: fixed sleeps, shared mutable data, order dependence.
- Test names describe the behavior a reader needs to understand.

## Review pass 7: readability

Check:

- Names say what the value or function does.
- The diff avoids clever one-liners in risky code.
- Comments explain why, not what the code already says.
- Dead code and debug output are removed.
- Formatting matches the project.

## Self-review note template

Add a short note to the PR or final report:

```markdown
Self-review:
- Requirement fit: <how the diff maps to the ask>
- Edge cases checked: <null, empty, boundary, permission, failure cases>
- Tests: <added or updated tests, plus any gap>
- Risks: <remaining risk or "None known">
- Not verified: <anything not run, with reason>
```

## Example finding

Useful self-review example:

```text
Found during self-review: the new retry loop can submit the payment form twice if the first request times out after the server processed it. Added an idempotency key and a test that simulates timeout after success.
```

## Finish rule

Do not open the PR until you can answer these three questions:

1. What is the riskiest line in this diff?
2. What input would break this change?
3. What test proves the main behavior works?
