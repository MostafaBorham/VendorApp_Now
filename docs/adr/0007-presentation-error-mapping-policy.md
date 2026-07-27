# 0007 Presentation Error Mapping Policy

## Status
Accepted

## Context
Feature screens and coordinators mapped failures to UI messages independently. Even when behavior was correct, the policy lived in scattered helper methods, which made consistency and future updates harder.

## Decision
We centralize failure-to-message resolution through `core/presentation/messaging/failure_message_resolver.dart`.

Presentation code now provides localized fallback message sets, while the resolver:
- preserves meaningful backend messages when appropriate,
- prefers localized network messages for transport failures,
- supports generic fallbacks for server, validation, conflict, and authorization cases.

## Consequences
- User-facing error behavior becomes more consistent across modules.
- New flows can adopt the same policy with less boilerplate.
- Localization stays in presentation, while failure classification stays shared.
