# ADR 0003: Value Objects and Query Objects at Application Boundaries

## Status
Accepted

## Context
Primitive-heavy signatures (`String`, `int`, scattered `page/search/status`
parameters) make call sites easier to misuse and harder to evolve safely.

## Decision
Application boundaries now prefer:
- value objects for identifiers and validated inputs:
  - `EmailAddress`
  - `SaudiPhoneNumber`
  - `OrderId`
  - `TicketId`
  - `SessionToken`
  - `VendorId`
- query/command objects for multi-parameter operations:
  - `FetchOrdersLogPageQuery`
  - `FetchVendorComplaintsPageQuery`
  - `ListSupportTicketsQuery`
  - `SetProductAvailabilityCommand`

## Consequences
- Boundary contracts are harder to misuse.
- Pagination/filter expansion no longer causes parameter sprawl.
- Domain typing becomes stronger without changing the visual UI layer.
