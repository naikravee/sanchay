# Sanchay — Application Architecture

## 1. Purpose

The purpose of this document is to record the application's architectural structure, technical approach, and key engineering decisions in one place.

The architecture is designed to support the current V1 requirements while providing a clean foundation for future versions of Sanchay.

The primary goals are:

* Maintain clear separation of concerns
* Keep business logic independent from the UI
* Make the application easy to test and maintain
* Allow new features to be added without unnecessarily affecting existing features
* Keep the codebase scalable without introducing unnecessary complexity

---

## 2. Product Version

Sanchay V1 focuses on providing the foundational experience for recording and understanding personal finances.

The initial V1 modules are:

1. Login
2. Dashboard
3. Categories
4. Insights
5. Settings
6. Budget

Additional features may be introduced in future versions based on user feedback, product requirements, and market demand.

The architecture should therefore allow new modules to be introduced without requiring major changes to the existing application structure.

---

## 3. Architectural Approach

Sanchay will follow a **feature-based architecture** with clear separation between presentation, business/domain logic, and data access.

Each feature will contain its own:

* Presentation layer
* Domain layer
* Data layer

This keeps feature-specific responsibilities together while maintaining separation of concerns.

The general flow of the application will be:

```text
UI
 ↓
BLoC / Cubit
 ↓
Repository
 ↓
Local Data Source
 ↓
Local Database
```

The UI is responsible for displaying information and collecting user interaction.

BLoC/Cubit manages presentation state and coordinates application operations.

Repositories provide an abstraction over data sources and prevent the presentation layer from directly depending on the database.

The data layer is responsible for communicating with the local database.

---

## 4. State Management

### BLoC

Sanchay will use **BLoC/Cubit** for state management.

Although V1 does not contain highly complex business flows, BLoC is being adopted to establish a consistent state-management approach that can scale as additional features are introduced.

The main reasons for using BLoC are:

* Clear separation between UI and business logic
* Predictable state transitions
* Testability
* Consistency across features
* Better scalability as the application grows

Business logic should not be placed directly inside widgets.

---

## 5. Dependency Injection

### GetIt

**GetIt** will be used for dependency injection.

Dependencies such as:

* BLoCs/Cubits
* Repositories
* Data sources
* Database services

will be registered through the dependency injection layer rather than being instantiated directly throughout the application.

This will improve:

* Testability
* Dependency management
* Maintainability
* Separation of concerns

---

## 6. Navigation

### GoRouter

**GoRouter** will be used for application navigation.

Navigation and route configuration will be kept separate from individual feature implementations.

This provides a centralized place for:

* Route definitions
* Navigation
* Route parameters
* Future authentication/redirect logic

---

## 7. Local Database

Sanchay V1 is designed as an **offline-first application**.

User financial data should therefore be stored locally on the device.

The database implementation will be selected as part of the initial development setup based on the project's requirements.

The application should follow this principle:

```text
Feature
   ↓
Repository
   ↓
Local Data Source
   ↓
Database
```

The UI and BLoC layers should not directly communicate with the database.

---

## 8. Feature-Based Project Structure

The application will follow a feature-based structure.

The initial structure will be:

```text
lib/
│
├── app/
│   ├── app.dart
│   ├── router/
│   └── theme/
│
├── core/
│   ├── database/
│   ├── errors/
│   ├── constants/
│   ├── utils/
│   └── security/
│
├── features/
│   │
│   ├── login/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   ├── models/
│   │   │   └── repositories/
│   │   │
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   ├── repositories/
│   │   │   └── usecases/
│   │   │
│   │   └── presentation/
│   │       ├── bloc/
│   │       ├── pages/
│   │       └── widgets/
│   │
│   ├── dashboard/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── categories/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── insights/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── settings/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   └── budget/
│       ├── data/
│       ├── domain/
│       └── presentation/
│
├── shared/
│   ├── widgets/
│   └── extensions/
│
└── main.dart
```

The complete internal structure of a feature will only be introduced when the feature actually requires those files or folders.

We should avoid creating large numbers of empty files or folders simply to satisfy the architecture diagram.

---

## 9. Layer Responsibilities

### Presentation

Responsible for:

* Screens/pages
* Widgets
* User interactions
* BLoC/Cubit
* UI state

The presentation layer should not directly access the database.

### Domain

Responsible for:

* Business entities
* Business rules
* Repository contracts
* Use cases where they provide meaningful value

The domain layer should remain independent of Flutter-specific UI concerns and database implementation details.

### Data

Responsible for:

* Database interaction
* Data sources
* Data models
* Repository implementations
* Mapping between stored data and domain entities

The data layer hides implementation details from the rest of the application.

---

## 10. Core vs Feature Responsibilities

### `core/`

Contains application-wide functionality that is not specific to a single feature.

Examples include:

* Database configuration
* Error handling
* Constants
* Utilities
* Security-related functionality

### `features/`

Contains functionality specific to individual product features.

Each feature should remain as self-contained as reasonably possible.

### `shared/`

Contains reusable UI components and extensions that are genuinely shared across multiple features.

Feature-specific widgets should remain inside their respective feature rather than being moved into `shared/` prematurely.

---

## 11. Engineering Principles

The following principles will guide implementation:

* UI should not contain business logic.
* UI should not directly access the database.
* BLoC/Cubit should manage presentation state and coordinate operations.
* Repositories should abstract data access.
* Dependencies should be injected rather than hardcoded.
* Loading, success, and failure states should be handled appropriately.
* User input should be validated.
* Code should remain readable and maintainable.
* Avoid unnecessary abstractions and over-engineering.
* Prefer focused classes and functions with clear responsibilities.
* New architecture decisions should be documented when they materially affect the project.

---

## 12. Architectural Goal

The goal of this architecture is not to introduce complexity for its own sake.

The goal is to establish clear boundaries so that Sanchay can remain:

**Simple → Correct → Maintainable → Testable → Scalable**

As the application evolves, architectural decisions should continue to be driven by actual requirements rather than by patterns introduced without a clear purpose.


-------------- NOTE -----------------------
There is one architectural decision I would not lock down yet: the exact local database. Your original development document explicitly says the database choice should be evaluated when we reach that implementation step rather than blindly assumed.

So your current architecture.md should say "Local Database — TBD / to be evaluated", as above, rather than prematurely declaring Drift or Isar.
