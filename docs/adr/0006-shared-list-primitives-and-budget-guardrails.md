# 0006 Shared List Primitives And Budget Guardrails

## Status
Accepted

## Context
Multiple presentation flows repeated the same search debounce, infinite scroll, and large-file growth patterns. This increased maintenance cost and made behavior drift between screens more likely over time.

## Decision
We standardize reusable list primitives in `core/presentation/controllers` for:
- debounced text queries,
- pagination scroll triggers,
- paginated controller state.

We also enforce tracked file-size budgets through `tool/quality/file_complexity_budgets.json` and automated tests so hotspot files do not silently grow again.

## Consequences
- Search and pagination behavior stay aligned across screens.
- Refactors can reuse the same primitives instead of duplicating logic.
- Large files become an explicit architecture concern, not an accidental outcome.
