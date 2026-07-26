# ADR 0002: Unified Application Failure Model

## Status
Accepted

## Context
Feature repositories throw different exception types with different semantics.
Presentation code had to know repository-specific exception details, which
caused duplicated error branching and uneven behavior across features.

## Decision
Application use cases now normalize failures into shared `AppFailure`
subclasses and return `AppResult<T>`.

Key building blocks:
- `AppFailure`
- `NetworkFailure`
- `ValidationFailure`
- `ConflictFailure`
- `ServerFailure`
- `AppResult<T>`

## Consequences
- Presentation handles a consistent error model.
- Repository exception diversity stays isolated behind application boundaries.
- CI and architecture tests can enforce this rule over time.
