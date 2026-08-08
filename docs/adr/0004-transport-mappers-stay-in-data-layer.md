# ADR 0004: Transport Mappers Stay In Data Layer

## Status
Accepted

## Context
Several domain and shared models had accumulated `fromJson`/`toJson` helpers. That mixed transport concerns with business objects and made it easy for payload-shape drift to leak across feature boundaries.

## Decision
All payload parsing and serialization now lives in data-layer mappers only. Domain models and shared models remain plain, transport-agnostic objects.

## Consequences
- Domain entities stay reusable and easier to reason about.
- API/cache schema changes are isolated to mapper files.
- Architecture tests and CI now guard against serialization helpers returning to `domain/entities` or `core/models`.
