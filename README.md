# Sanchay

**An offline-first personal expense tracker built with Flutter.**

Sanchay is an Android-first personal finance application designed to make everyday expense tracking simple, reliable, and privacy-conscious.

It follows a local-first approach: financial data is stored on the device, without requiring users to create an online account or depend on a cloud backend.

> **Status: In active development — V1**

## Product Overview

Sanchay aims to help users understand and manage their personal finances through:

- Quick expense recording.
- Category-wise expense tracking.
- Monthly income management.
- Spending limits and budget monitoring.
- Monthly spending summaries and insights.
- Offline access to locally stored financial data.

## Engineering Focus

This project is being built with an emphasis on practical software engineering:

- Feature-first project organization.
- Separation of presentation, domain, and data responsibilities.
- Repository abstractions and use-case-driven business logic.
- Local persistence using SQLite and Drift.
- Database constraints and referential integrity.
- Testable business logic and repository implementations.
- Integer-based monetary storage to avoid floating-point precision issues.

## Technology Stack

| Area | Technology |
|---|---|
| Framework | Flutter |
| Language | Dart |
| State management | BLoC(flutter_bloc) |
| Local Database | SQLite, Drift |
| Dependency injection | GetIt |
| Navigation | go_router |
| Architecture | Feature-first, Clean Architecture principles |
| Testing | Flutter Test |

## Architecture

The application uses a feature-first structure, separating shared infrastructure from individual product features.

```text
sanchay/
├── lib/
│   ├── app/
│   │   ├── router/
│   │   └── theme/
│   ├── core/
│   │   └── database/
│   │       ├── tables/
│   │       ├── app_database.dart
│   │       └── database_initializer.dart
│   ├── features/
│   │   ├── Dashboard/
│   │   ├── Expenses/
│   │   ├── Income/
│   │   ├── Insights/
│   │   ├── Login/
│   │   └── Settings/
│   └── shared/
├── docs/
├── test/
├── pubspec.yaml
└── README.md
```

### Key Design Decisions

**Local-first persistence**

SQLite with Drift provides structured local storage and compile-time query support.

**Money representation**

Monetary amounts are stored as integer paise rather than floating-point rupee values.

**Data integrity**

Database constraints, foreign keys, unique monthly income records, and soft deletion help preserve consistency.

**Separation of concerns**

Domain repository contracts are independent of their Drift-based data implementations.

## Implementation Progress

### Completed

- [x] Flutter project foundation and theme setup.
- [x] Local SQLite database integration using Drift.
- [x] Database table definitions and constraints.
- [x] First-launch username onboarding with local user persistence.
- [x] Default category seeding.
- [x] Category repository with CRUD operations and soft deletion.
- [x] Expense repository with CRUD operations, date filtering, and soft deletion.
- [x] Monthly income repository.
- [x] Dashboard summary calculation use case.
- [x] Unit tests for repositories and dashboard calculations.

### Remaining for V1

- [ ] Implement user-facing expense creation, editing, and deletion screens.
- [ ] Dashboard UI and navigation integration.
- [ ] Transaction history UI.
- [ ] Insights and budget presentation.
- [ ] Settings and application preferences.
- [ ] Android release validation.

## Database Documentation

The database schema and its design decisions are documented separately:

[View Database Schema](sanchay/docs/database/schema.md)

## Getting Started

### Prerequisites

- Flutter SDK 3.38.2 or compatible.
- Dart SDK compatible with the Flutter SDK.
- Android Studio or VS Code.
- Android emulator or physical device.

### Clone the Repository

```bash
git clone https://github.com/naikravee/sanchay.git
cd sanchay/sanchay
```

### Install Dependencies

```bash
flutter pub get
```

### Generate Drift Code

```bash
dart run build_runner build
```

### Run the Application

```bash
flutter run
```

## Testing and Analysis

Run all tests:

```bash
flutter test
```

Run static analysis:

```bash
flutter analyze
```

## Project Goals

Sanchay is both a practical personal finance application and an opportunity to apply production-oriented engineering practices to an independently developed Flutter project.

The focus is on correctness, maintainability, data integrity, offline-first design, and testable business logic.

## License

No open-source license has been added yet.
