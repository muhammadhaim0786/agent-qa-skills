---
name: api-contract-check
description: Use when verifying an API against an OpenAPI spec, documented contract, client expectation, or previous response shape. This skill checks status codes, schema drift, error shapes, and backward compatibility.
---

# API Contract Check

Verify that the API behaves the way clients were promised it would behave. A `200` response with the wrong shape is still a contract failure.

## Inputs to gather

Use the best available source of truth, in this order:

1. OpenAPI or Swagger document.
2. Published API docs.
3. Client code that consumes the endpoint.
4. Previous known-good responses.
5. Tests that encode the contract.

If sources disagree, report the disagreement. Do not silently pick the source that makes the current code pass.

## Workflow

1. List the endpoints in scope.
2. For each endpoint, record:
   - Method and path.
   - Auth requirement.
   - Required and optional request fields.
   - Success status codes.
   - Error status codes and error body shape.
   - Response fields, types, nullability, and enum values.
3. Exercise the happy path with realistic data.
4. Exercise negative paths that clients depend on:
   - Missing required field.
   - Invalid type.
   - Unauthorized request.
   - Forbidden request.
   - Missing resource.
   - Boundary value.
5. Compare actual responses against the contract field by field.
6. Check side effects when the endpoint writes data.
7. Classify each mismatch by compatibility risk.
8. Write up findings with request, response, expected contract, and impact.

## Checklist

For every endpoint, check:

- Status code matches the spec for success and failure.
- Required response fields are present.
- Field types match: string, number, boolean, array, object, null.
- Nullable fields are truly allowed to be null.
- Enum values match the documented set.
- Dates use the documented format and timezone behavior.
- Pagination fields are present and consistent when the endpoint lists data.
- Error responses use the documented shape.
- Error messages do not leak stack traces, SQL, secrets, or internal paths.
- Auth failures return the documented status, usually `401` or `403` as specified.
- Unknown fields in requests are handled as documented: ignored, rejected, or accepted.
- Deprecated fields still behave as promised until removal is announced.

## Schema drift signals

Flag these as drift:

- A field was renamed.
- A field moved inside or outside a nested object.
- A string became a number, or a number became a string.
- An array became a single object.
- A required field became optional in practice because it is often missing.
- An enum gained a value that old clients cannot handle.
- Error shape changed from `{ error: string }` to another structure without notice.

## Backward compatibility breaks

Treat these as high risk:

- Removing a response field that clients read.
- Renaming a field without keeping the old field during a transition.
- Tightening validation so previously valid requests now fail.
- Changing a success status code, such as `200` to `204`, when clients parse a body.
- Changing pagination defaults in a way that hides data.
- Changing error codes that clients branch on.
- Changing date, money, or ID formats.

Lower risk changes still need a note:

- Adding a new optional response field.
- Adding a new endpoint.
- Adding a new enum value when clients are known to handle unknown values safely.

## Example checks

For `GET /api/users/{id}`:

```text
Expected: 200 with id, email, displayName, createdAt
Check: id is string, email is string, createdAt is ISO 8601
Negative: missing user returns 404 with documented error shape
Auth: no token returns 401, not 500
```

For `POST /api/orders`:

```text
Expected: 201 with order id and total
Check: total equals sum of item prices plus tax rule from the contract
Negative: empty items returns 400 with field-level error for items
Compatibility: response still includes legacy field `orderNumber` during migration
```

## Finding template

```markdown
Endpoint: POST /api/orders
Contract source: openapi.yaml, Orders API v2.4
Mismatch: Response omits `currency`
Expected: `currency` is required and equals the order currency
Actual: Field missing in 201 response
Impact: Mobile client crashes when rendering the confirmation screen
Risk: Backward compatibility break
Suggested fix: Restore `currency`, add a contract test for required fields
```

## Test guidance

When you add or recommend tests:

- Add schema validation for success responses.
- Add at least one negative test per important error shape.
- Add compatibility tests for fields that known clients consume.
- Keep contract tests fast and independent from fragile seed data.
- Name tests by endpoint and contract rule, not by implementation detail.

## Completion standard

Finish with:

- Endpoints checked.
- Contract source used.
- Mismatches found, grouped by risk.
- Checks that passed.
- Anything you could not verify, such as an authenticated role you did not have.
