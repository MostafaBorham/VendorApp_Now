# ADR 0005: Use Cases Depend On Repository Contracts

## Status
Accepted

## Context
Multiple use cases were depending directly on concrete repository implementations from the data layer. That made application policy harder to isolate and weakened feature-level substitutability in tests and future refactors.

## Decision
Each feature now exposes repository contracts from the domain layer. Use cases and application services depend on those contracts, while composition roots keep instantiating the concrete data repositories.

## Consequences
- Application policy is decoupled from data implementation details.
- Presentation and tests can inject contract-compatible fakes without importing data internals.
- Architecture tests and CI now fail if use cases import `data/repositories` directly.
