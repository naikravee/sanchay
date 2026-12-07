# Sanchay

**An offline-first personal expense tracker built with Flutter.**

Sanchay is an Android-first personal finance application focused on making expense tracking simple, reliable, and privacy-conscious. It is being developed with a local-first architecture, keeping financial data on the user's device.

> **Development status:** V1 is under active development. Core database infrastructure, repository implementations, and dashboard summary logic are in place. The complete user-facing application is not yet release-ready.

## Product Goals

- Record everyday expenses with minimal effort.
- Track spending across categories and date ranges.
- Maintain optional monthly income and spending limits.
- Provide meaningful monthly spending insights.
- Keep financial data locally on the device.
- Work without requiring an account or cloud connection.

## Technology Stack

| Area | Technology |
|---|---|
| Framework | Flutter |
| Language | Dart |
| State management | BLoC / Cubit |
| Local database | SQLite with Drift |
| Dependency injection | GetIt |
| Navigation | go_router |
| Architecture | Feature-first, Clean Architecture principles |
| Testing | Flutter Test |

## Architecture

The project follows a feature-first structure with separation between presentation, domain, and data responsibilities.

```text
lib/
├── app/
│   ├── router/
│   └── theme/
├── core/
│   └── database/
│       ├── tables/
│       ├── app_database.dart
│       └── database_initializer.dart
├── features/
│   ├── Dashboard/
│   ├── Expenses/
│   ├── Income/
│   ├── Insights/
│   ├── Login/
│   └── Settings/
└── shared/
```

### Architectural principles

- Business logic is separated from UI and persistence.
- Domain repositories are defined through abstractions.
- Data-layer implementations handle Drift database operations.
- Use cases encapsulate application-specific business operations.
- Database initialization creates the local user and seeds default categories.
- Monetary amounts are stored as integer paise to avoid floating-point precision issues.

## Current Implementation

### Implemented

- Local SQLite database setup using Drift.
- Database tables and schema constraints.
- Automatic local user initialization.
- Default category seeding.
- Category repository with CRUD operations and soft deletion.
- Expense repository with CRUD operations, date-range filtering, and soft deletion.
- Monthly income repository with one income record per user per month.
- Dashboard summary use case with spending totals, transaction count, daily average, and category-wise totals.
- Unit tests for repositories and dashboard summary logic.

### Planned for V1

- Expense entry and editing screens.
- Dashboard UI.
- Transaction history.
- Monthly insights and budget tracking.
- Settings and application preferences.
- Final Android release preparation.

## Database Design

Sanchay uses SQLite through Drift.

Key design decisions:

- Integer paise for monetary values.
- UTC timestamps.
- Foreign-key relationships.
- Database-level constraints for positive amounts and valid date formats.
- Soft deletion for categories and expenses.
- Unique user/month constraint for monthly income.
- Versioned database schema for future migrations.

See [Database Schema](docs/database/schema.md) for details.

## Getting Started

### Prerequisites

- Flutter SDK (project developed with Flutter 3.38.2).
- Dart SDK compatible with the Flutter version.
- Android Studio or VS Code.
- Android emulator or physical Android device.

### Setup

```bash
git clone <repository-url>
cd sanchay
flutter pub get
dart run build_runner build
flutter run
```

Replace `<repository-url>` with the actual GitHub repository URL.

## Running Tests

Run the complete test suite:

```bash
flutter test
```

Run static analysis:

```bash
flutter analyze
```

## Project Status

This project is being developed incrementally, with an emphasis on maintainable architecture, testable business logic, local data integrity, and practical engineering decisions.

## License

License to be determined.