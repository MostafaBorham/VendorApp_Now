# ADR 0001: Use Cases Over Broad Service Providers

## Status
Accepted

## Context
Presentation code was depending on broad `*ServiceProvider` objects. This kept
widgets and providers coupled to multi-purpose application services instead of
focused business operations.

## Decision
Presentation now depends on focused use cases such as:
- `LoginVendorUseCase`
- `FetchOrdersLogPageUseCase`
- `SubmitVendorComplaintUseCase`
- `CreateSupportTicketUseCase`

Feature `*_providers.dart` files act as composition roots that wire
repositories, transitional services, and use cases together.

## Consequences
- Presentation boundaries are more explicit.
- Each interaction is easier to test and reason about.
- New feature logic can grow by adding a use case instead of inflating a
  catch-all service.
