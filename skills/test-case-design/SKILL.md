---
name: test-case-design
description: Use when designing test cases from a requirement, user story, spec, or bug report. This skill applies equivalence partitioning, boundary value analysis, negative testing, and state transitions with a worked example.
---

# Test Case Design

Design test cases from the requirement, not from the implementation. Cover behavior users depend on, boundaries where defects hide, and invalid inputs real systems receive.

## Workflow

1. Extract testable rules from the requirement:
   - Inputs and allowed values.
   - Outputs and side effects.
   - Roles and permissions.
   - States and allowed transitions.
   - Errors and messages.
   - Limits, formats, and timing rules.
2. Mark anything ambiguous. Ask for clarification or state the assumption beside the case.
3. Split inputs into equivalence classes.
4. Add boundary values for every numeric, length, date, or quantity rule.
5. Add negative cases for invalid, missing, and unauthorized input.
6. Add state transition cases when the feature has a lifecycle.
7. Prioritize by risk and user impact.
8. Write each case with setup, steps, and expected result.

## Equivalence partitioning

Group inputs that should behave the same way. Test one representative from each group, then add boundaries where groups meet.

Example classes for an age field that accepts 18 to 65:

- Below range: 0 to 17.
- Valid range: 18 to 65.
- Above range: 66 and higher.
- Invalid type: blank, text, decimal if decimals are not allowed.

Do not test every number in a class unless the class is small or the risk is high.

## Boundary value analysis

For a range `min` to `max`, test:

- `min - 1`
- `min`
- `min + 1`
- `max - 1`
- `max`
- `max + 1`

Apply the same idea to text length, file size, quantity, discount percentage, dates, list size, and pagination.

## Negative cases

Always consider:

- Missing required field.
- Wrong type or format.
- Invalid role or permission.
- Duplicate value where uniqueness matters.
- Expired, revoked, or already used token or code.
- Resource that does not exist.
- Operation repeated twice.
- Dependency failure, such as payment provider or email service down.

Negative expected results must be specific: status code, message, no data written, no email sent, or no charge created. "It fails" is not an expected result.

## State transitions

When a feature has states, list them and test valid and invalid moves.

Example order states: Draft, Paid, Shipped, Delivered, Cancelled, Refunded.

Test:

- Each valid transition once.
- Important invalid transitions, such as Draft to Delivered.
- Actions blocked in final states.
- Side effects of each transition, such as email, stock, or balance changes.

## Test case format

```markdown
ID: TC-01
Title: <behavior being verified>
Priority: High / Medium / Low
Preconditions: <data, role, state>
Steps:
1. <action>
2. <action>
Expected:
- <observable result>
- <side effect or absence of side effect>
```

## Worked example

Requirement: "Users can apply one discount code to an order. Codes give 5 to 50 percent off. Expired codes are rejected. A code cannot be reused on the same order."

Equivalence classes: valid code in range, expired code, unknown code, no code.

Boundary cases: 5 percent discount, 50 percent discount, second application of the same code on the same order.

```markdown
ID: TC-DISC-01
Title: Apply a valid 5 percent code
Priority: High
Preconditions: Cart total is 10,000. Code SAVE5 is active and gives 5 percent off.
Steps:
1. Apply SAVE5.
Expected: Discount is 500. Payable total is 9,500. Code is recorded once on the order.

ID: TC-DISC-02
Title: Apply a valid 50 percent code
Priority: High
Preconditions: Cart total is 10,000. Code HALF is active and gives 50 percent off.
Steps:
1. Apply HALF.
Expected: Discount is 5,000. Payable total is 5,000.

ID: TC-DISC-03
Title: Reject an expired code
Priority: High
Preconditions: Code OLD10 expired yesterday.
Steps:
1. Apply OLD10.
Expected: The expired-code error is shown or returned as specified. Discount stays 0. No code is recorded.

ID: TC-DISC-04
Title: Prevent reuse on the same order
Priority: High
Preconditions: SAVE5 is already applied to the order.
Steps:
1. Apply SAVE5 again.
Expected: The second application is rejected or ignored exactly as specified. Discount does not double.
```

## Prioritization rules

Mark High when failure would cause money loss, wrong charge, data loss, security exposure, a blocked core flow, or legal, tax, or compliance errors.

Mark Medium for important but recoverable behavior. Mark Low for cosmetic or rare edge behavior, unless many users hit it daily.

## Finish checklist

- Every rule in the requirement has at least one case.
- Boundaries are covered where limits exist.
- Negative cases name the exact expected behavior.
- State transitions include at least one invalid move.
- Cases are ordered by risk, not by the order you thought of them.
