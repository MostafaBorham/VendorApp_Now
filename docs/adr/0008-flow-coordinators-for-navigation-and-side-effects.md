# 0008 Flow Coordinators For Navigation And Side Effects

## Status
Accepted

## Context
Several screens owned navigation, dialogs, sheets, and post-navigation refresh logic directly inside widget state classes. This mixed rendering concerns with workflow orchestration and made screens harder to test and evolve.

## Decision
We introduce feature-scoped flow coordinators backed by a shared `AppNavigator` abstraction.

Current coordinated flows include:
- support tickets navigation and refresh handoff,
- orders details and reject-reason flows,
- submission details navigation.

Widgets remain responsible for rendering, while coordinators own cross-screen workflow steps.

## Consequences
- Widget classes carry less orchestration logic.
- Navigation rules can be reused and tested in one place.
- Future flow changes avoid spreading route and dialog knowledge across multiple widgets.
