# Personal Expense Tracker

## Product Requirements Document — V1

**Document Status:** Draft
**Release:** V1.0 — MVP
**Platform:** Android first; architecture ready for iOS
**Primary Market:** India
**Target User:** Working professionals and young adults
**Product Type:** Offline-first personal finance application

---

# 1. Product Vision

Build a simple, fast and trustworthy personal expense tracker that helps users:

> **Record expenses in seconds, understand where their money goes, and stay within their monthly spending limit.**

The product should prioritize **simplicity and consistency of use** over a large number of financial features.

The application is not intended to replace banking, accounting, investment or tax-management applications.

---

# 2. Problem Statement

Many users know their monthly income but do not have a clear understanding of where their money is being spent.

Existing approaches have common problems:

* Manual spreadsheets require too much effort.
* Notes applications do not provide useful analysis.
* Banking applications show transactions but may not provide personal categorization and budgeting.
* Complex finance applications require users to configure too much before they become useful.

The product should reduce the effort required to track spending and convert transaction history into simple, actionable information.

---

# 3. Target User

## Primary Persona

### Working Professional

Typical characteristics:

* Receives a monthly salary or regular income.
* Uses UPI, cash, debit/credit cards and bank transfers.
* Makes frequent small transactions.
* Wants to understand monthly spending.
* Does not want to maintain spreadsheets.
* Is willing to manually record expenses if the process is extremely quick.
* Wants basic budgeting rather than complex financial planning.

### Primary User Goal

> "I want to know where my money is going and whether I am spending too much."

---

# 4. Product Principles

The following principles should guide every product and technical decision.

### 4.1 Fast

Adding an expense should take approximately **3–5 seconds** for a returning user.

### 4.2 Simple

The user should not need financial knowledge to use the application.

### 4.3 Offline-first

Core expense tracking must work without an internet connection.

### 4.4 Private

Personal financial data should remain on the user's device in V1.

### 4.5 Useful, not noisy

Notifications, insights and visualizations should provide genuine value rather than increase engagement artificially.

### 4.6 Progressive complexity

Start with simple expense tracking.

Add advanced financial capabilities only after validating that users actually need them.

---

# 5. V1 Product Scope

V1 will contain five core areas:

1. Dashboard
2. Add Expense
3. Transactions
4. Insights
5. Settings

The primary V1 workflow is:

**Open → Add Expense → Save → Continue spending → Review dashboard → Understand spending**

---

# 6. V1 Functional Requirements

## 6.1 Onboarding

The first launch should require minimal setup.

User can configure:

* Name — optional
* Currency — default INR
* Monthly spending limit — optional
* Preferred payment method — optional

No mandatory account creation.

### Goal

The user should reach the expense-entry screen within approximately one minute of installing the application.

---

# 7. Expense Management

## 7.1 Add Expense

Required fields:

* Amount
* Category
* Date

Optional fields:

* Note
* Payment method

Defaults:

* Date = current date
* Payment method = user's last/default selection

### Categories

Initial categories:

* Food
* Travel
* Shopping
* Bills
* Entertainment
* Health
* Education
* Other

The user can create custom categories.

### Validation

* Amount must be greater than zero.
* Maximum reasonable amount must be enforced.
* Category is required.
* Date cannot be invalid.
* Notes have a reasonable character limit.

---

# 8. Edit and Delete Expenses

Users must be able to:

* View an expense.
* Edit an expense.
* Delete an expense.
* Confirm destructive actions.

Deletion should require confirmation to prevent accidental data loss.

---

# 9. Dashboard

The dashboard is the primary screen.

It should answer three questions:

### How much have I spent?

Example:

**₹18,450**

### Where did I spend it?

Example:

Food — ₹5,200
Travel — ₹3,400
Shopping — ₹4,800

### Am I within my limit?

Example:

**₹18,450 / ₹40,000**

**₹21,550 remaining**

If a monthly limit is configured:

* On track
* Approaching limit
* Over limit

The application should avoid complex financial scoring in V1.

---

# 10. Monthly Spending

Users can select a month and view:

* Total expenses
* Category totals
* Number of transactions
* Average daily spending
* Monthly budget
* Remaining budget

The user can compare the current month with the previous month.

Example:

> Spending is 12% lower than last month.

This comparison should be descriptive rather than presented as financial advice.

---

# 11. Transactions

Users can view all recorded transactions.

Each transaction displays:

* Category
* Amount
* Date
* Optional note
* Payment method

Users can:

* Search
* Filter by category
* Filter by date
* Sort by date/amount
* Edit
* Delete

Pagination/lazy loading should be used if the local dataset becomes large.

---

# 12. Insights

V1 should contain a small number of useful insights.

Examples:

### Category insight

> Food is your highest spending category this month.

### Comparison insight

> You spent ₹1,250 less than last month.

### Daily spending insight

> Your average daily spending this month is ₹620.

### Budget insight

> You have ₹12,000 remaining for the month.

Insights should be generated from local data.

No AI is required for V1.

---

# 13. Budget

The user can optionally define:

### Monthly spending limit

Example:

**₹40,000**

The application calculates:

* Total spent
* Remaining amount
* Percentage used
* Average amount available per remaining day

Example:

> ₹21,550 remaining
> ₹718/day available

This is intended as a simple spending-awareness feature, not financial advice.

---

# 14. Recurring Expenses

A lightweight recurring-expense feature may be included in V1 if development remains within scope.

Examples:

* Rent
* Internet
* Subscription
* Gym
* Insurance

User specifies:

* Name
* Amount
* Category
* Frequency
* Start date

The application creates the corresponding expense automatically according to the configured schedule.

If this increases V1 complexity significantly, it should move to V1.1.

---

# 15. Payment Methods

Initial methods:

* Cash
* UPI
* Debit Card
* Credit Card
* Bank Transfer
* Other

Payment method is optional and should not block quick expense entry.

---

# 16. Security & Privacy

Because the application stores personal financial information, security is a product requirement rather than a later enhancement.

## V1

* Local-only financial data.
* No unnecessary permissions.
* No financial data sent to a backend.
* Optional biometric application lock.
* Secure handling of any sensitive local configuration.
* Avoid logging transaction details in production logs.
* No hardcoded secrets.

The implementation should follow relevant mobile-security practices around local authentication and storage. OWASP MASVS specifically covers secure storage and local authentication for mobile applications.

### Important product decision

V1 will **not require user registration or cloud authentication**.

This reduces friction and reduces the amount of sensitive data the product needs to manage.

---

# 17. Data Model

Core entities:

## Expense

* id
* amount
* categoryId
* date
* note
* paymentMethod
* createdAt
* updatedAt

## Category

* id
* name
* icon
* isDefault
* createdAt

## Budget

* id
* month
* amount
* createdAt
* updatedAt

## RecurringExpense

* id
* name
* amount
* categoryId
* paymentMethod
* frequency
* nextOccurrence
* isActive

## AppSettings

* currency
* defaultPaymentMethod
* biometricEnabled
* themeMode
* onboardingCompleted

---

# 18. V1 Navigation

Recommended navigation:

**Home**

* Dashboard
* Quick Add

**Transactions**

* Transaction history
* Search
* Filters

**Insights**

* Monthly summary
* Category breakdown
* Trends

**Settings**

* Budget
* Categories
* Recurring expenses
* Security
* Appearance
* Currency
* About

The primary action should remain accessible from the main navigation.

---

# 19. UX Requirements

The application should feel:

* Fast
* Clean
* Modern
* Calm
* Financially trustworthy
* Easy to understand

Avoid:

* Excessive animations
* Excessive onboarding
* Large numbers of configuration screens
* Complex charts
* Gamification
* Unnecessary notifications
* Financial jargon

### Key UX metric

A returning user should be able to record a normal expense with minimal interaction.

---

# 20. Technical Architecture

The project should demonstrate production-quality Flutter engineering without unnecessary architectural complexity.

Flutter's current architecture guidance recommends separation of UI and data layers, repository abstractions, dependency injection, unidirectional data flow and testing of architectural components.

## Recommended structure

```text
lib/
├── app/
│   ├── router/
│   ├── theme/
│   └── app.dart
│
├── core/
│   ├── database/
│   ├── errors/
│   ├── constants/
│   ├── utils/
│   └── security/
│
├── features/
│   ├── dashboard/
│   ├── expenses/
│   ├── categories/
│   ├── insights/
│   ├── budget/
│   ├── recurring_expenses/
│   └── settings/
│
├── shared/
│   ├── widgets/
│   └── extensions/
│
└── main.dart
```

Each major feature should be independently organized.

---

# 21. Architecture Pattern

Use:

### Presentation

* Flutter widgets
* BLoC/Cubit
* UI state

### Domain/business logic

Only where business logic becomes meaningful.

Examples:

* Calculate monthly spending
* Calculate remaining budget
* Generate spending insights

A full use-case class for every simple CRUD operation is unnecessary.

### Data

* Repository interfaces
* Repository implementations
* Local database
* Data models

This keeps the architecture interview-friendly while avoiding artificial complexity.

---

# 22. State Management

Use:

**flutter_bloc**

Recommended pattern:

```text
UI
 ↓
BLoC / Cubit
 ↓
Repository
 ↓
Local Data Source
 ↓
Database
```

UI should not directly access the database.

---

# 23. Dependency Injection

Use dependency injection for:

* Repositories
* Database
* Services
* BLoCs/Cubits

Use **GetIt** or Flutter's recommended dependency-injection approach.

The important interview point is not the package itself; it is demonstrating that dependencies are not hardcoded throughout the UI.

---

# 24. Local Database

V1 should use a local database rather than storing transactions as JSON/preferences.

Recommended options:

* Drift
* Isar

Select one during technical design based on query requirements and long-term maintainability.

The database must support:

* Insert
* Update
* Delete
* Search
* Filtering
* Date-range queries
* Category queries
* Aggregations

---

# 25. Navigation

Use:

**go_router**

Navigation requirements:

* Deep-link-ready routing structure
* Route guards where necessary
* Clean separation between navigation and UI

Flutter currently recommends `go_router` for most Flutter applications.

---

# 26. Testing Strategy

Testing is a major part of this portfolio project.

## Unit tests

Test:

* Expense calculations
* Budget calculations
* Category aggregation
* Monthly summaries
* Insight generation
* Validation
* Repository behavior

## BLoC tests

Test:

* Initial states
* Loading states
* Success states
* Error states
* Add expense
* Update expense
* Delete expense
* Filtering

## Widget tests

Test:

* Add expense form
* Dashboard
* Transaction list
* Empty states
* Validation
* Navigation

## Integration tests

At least one end-to-end flow:

```text
Launch app
→ Add expense
→ Save
→ Dashboard updates
→ Transaction appears
```

Flutter's current architecture guidance explicitly recommends testing services/repositories/view models separately as well as widget/routing/DI behavior.

---

# 27. Code Quality

The project should include:

* `flutter_lints`
* Consistent naming
* Small reusable widgets
* Immutable state where practical
* No business logic inside widgets
* Meaningful error handling
* No debug prints in production
* Documentation for non-obvious decisions

CI should fail when:

* Formatting fails
* Static analysis fails
* Tests fail

---

# 28. CI/CD

The project should demonstrate modern mobile CI/CD.

## GitHub Actions

Pipeline:

```text
Pull Request
    ↓
Flutter format check
    ↓
Flutter analyze
    ↓
Unit tests
    ↓
Widget tests
    ↓
Build verification
```

Release pipeline:

```text
Version/tag
    ↓
Tests
    ↓
Build Android App Bundle
    ↓
Sign release
    ↓
Deploy to testing track
```

Codemagic can be introduced later if required, but GitHub Actions is sufficient for V1.

---

# 29. Environments

V1 should have at least:

* Development
* Production

Configuration should not be hardcoded.

The architecture should allow future:

* Staging
* Production

environments without restructuring the application.

---

# 30. Analytics

V1 should avoid collecting unnecessary financial information.

If analytics are added, they should measure product behavior without sending transaction amounts or financial details.

Useful events:

* `app_opened`
* `expense_created`
* `expense_updated`
* `expense_deleted`
* `budget_created`
* `filter_used`
* `insights_viewed`

Do **not** send:

* Expense amount
* Expense note
* Financial transaction details

unless there is a clearly justified future privacy model.

---

# 31. Crash Monitoring

Production release should include crash monitoring.

Candidate:

* Firebase Crashlytics

The application should be able to identify:

* Crash frequency
* Affected app version
* Device/OS information
* Stack traces

No personal financial data should be included in crash logs.

---

# 32. Performance Requirements

The app should:

* Open quickly on a normal mid-range Android device.
* Keep scrolling smooth with large transaction lists.
* Avoid unnecessary database queries.
* Avoid rebuilding large portions of the widget tree.
* Perform aggregation efficiently.
* Remain usable with thousands of local transactions.

---

# 33. Accessibility

V1 should include basic accessibility standards:

* Adequate touch targets
* Semantic labels
* Readable typography
* Sufficient contrast
* Support for system text scaling where practical
* Do not communicate information through color alone

---

# 34. Offline Requirements

The following must work completely offline:

* Add expense
* Edit expense
* Delete expense
* View transactions
* Search/filter
* Dashboard
* Insights
* Budget
* Categories
* Recurring expense configuration

Internet connection should not be required for core functionality.

---

# 35. V1 Explicitly OUT OF SCOPE

The following should **not** be built in V1:

* Bank account integration
* Automatic bank transaction import
* UPI transaction integration
* Investment tracking
* Stock/crypto tracking
* Credit score
* Loans
* Tax calculation
* AI chatbot
* OCR receipt scanning
* Shared wallets
* Family accounts
* Multi-user accounts
* Cloud synchronization
* Web application
* Subscription billing
* Advertisements
* Complex financial planning
* Financial recommendations

This scope protection is important.

A smaller, polished product is more valuable for the first release than a large unfinished application.

---

# 36. Future Releases

## V1.1 — Reliability & Convenience

Focus:

* User feedback
* Bug fixes
* UX improvements
* Recurring expenses if not included in V1
* CSV export
* Backup/export
* Improved filtering
* More useful insights

---

## V1.2 — Cloud & Device Continuity

Potential features:

* Optional account
* Firebase Authentication
* Cloud backup
* Restore data
* Multi-device synchronization

Cloud functionality should be optional rather than mandatory.

---

## V2 — Smarter Expense Management

Potential features:

* Receipt scanning
* Automatic category suggestions
* Subscription tracking
* More advanced budgets
* Spending alerts
* Custom financial periods
* Improved analytics

---

## V3 — Shared & Intelligent Finance

Only pursue if user feedback validates the need:

* Shared expenses
* Family/shared wallets
* AI-powered natural-language queries
* Advanced financial insights
* Multiple accounts
* Cross-device ecosystem
* Web companion application

These are **future opportunities, not commitments**.

---

# 37. Monetization Strategy

V1 should prioritize product validation over monetization.

Recommended initial model:

**Free**

No advertisements in the first release.

Potential future model:

### Free

* Basic expense tracking
* Basic dashboard
* Basic insights

### Premium

Potentially:

* Cloud backup
* Advanced insights
* Receipt scanning
* Advanced reports
* Multiple wallets
* Export features

Do not introduce paid features until the product demonstrates repeat usage.

---

# 38. Privacy Positioning

The product should communicate a simple promise:

> **Your expenses belong to you.**

V1's local-first architecture allows a strong privacy proposition because financial transactions do not need to be uploaded to a backend.

A proper privacy policy and Play Store Data Safety declaration must still be completed accurately based on the final implementation.

---

# 39. Release Acceptance Criteria

V1 is considered ready when:

### Product

* [ ] User can complete onboarding.
* [ ] User can add an expense in a few seconds.
* [ ] User can edit/delete expenses.
* [ ] Dashboard accurately reflects transactions.
* [ ] User can configure a monthly budget.
* [ ] User can view monthly spending.
* [ ] User can filter/search transactions.
* [ ] User can view useful spending insights.
* [ ] Core functionality works offline.

### Engineering

* [ ] Architecture is documented.
* [ ] Repository pattern implemented.
* [ ] State management implemented consistently.
* [ ] Dependency injection implemented.
* [ ] Database queries tested.
* [ ] Unit tests implemented.
* [ ] Widget tests implemented.
* [ ] Critical integration flow tested.
* [ ] Static analysis passes.
* [ ] CI pipeline passes.
* [ ] Release build succeeds.

### Security

* [ ] No unnecessary permissions.
* [ ] No sensitive data in logs.
* [ ] Biometric lock implemented securely if included.
* [ ] Sensitive local data handled appropriately.
* [ ] Production configuration contains no secrets.
* [ ] Privacy policy prepared.

OWASP MASVS provides an appropriate industry baseline for mobile storage, authentication, network, privacy and other security considerations.

### Release

* [ ] Application icon finalized.
* [ ] Splash screen finalized.
* [ ] Store screenshots prepared.
* [ ] Store description prepared.
* [ ] Privacy policy published.
* [ ] Data Safety information completed.
* [ ] Android App Bundle generated.
* [ ] Release signing configured.
* [ ] Internal testing completed.
* [ ] Closed testing completed.
* [ ] Production release submitted.

For a newly created personal Play Console account, Google currently requires a closed test with at least **12 opted-in testers for 14 continuous days** before production access can be requested. Google says the subsequent production-access review is usually 7 days or less, though it can take longer.

---

# 40. Portfolio & Interview Objective

This project is intentionally designed to demonstrate more than Flutter UI development.

The project should allow the developer to discuss:

### Flutter

* Widget architecture
* BLoC
* Forms and validation
* Navigation
* Responsive UI
* Performance
* Platform APIs

### Architecture

* Separation of concerns
* Repository pattern
* Dependency injection
* Unidirectional data flow
* Local persistence
* Feature-based architecture

### Engineering

* Unit testing
* Widget testing
* Integration testing
* Error handling
* CI/CD
* Release management
* Environment configuration

### Mobile

* Android release process
* App signing
* Play Console
* Permissions
* Biometrics
* Local storage
* App lifecycle

### Security

* Local data protection
* Secure authentication
* Privacy
* Sensitive-data logging
* OWASP mobile security principles

### Product

* User persona
* MVP definition
* Scope management
* Product analytics
* User feedback
* Iterative releases

---

# 41. Definition of Success

The first release is not judged by the number of features.

V1 succeeds if:

1. A new user understands the application without explanation.
2. Adding an expense is extremely quick.
3. The dashboard provides immediate value.
4. Users can consistently track expenses for several days.
5. The application works reliably offline.
6. No critical data-loss or calculation bugs exist.
7. The application passes testing and Play Store review.
8. The project demonstrates production-quality Flutter engineering.

---

# 42. V1 North Star

The product should optimize for one behavior:

> **"I spent money → I recorded it → I understand my spending."**

Everything that does not strengthen this loop should be questioned before being added to V1.

---

# 43. Recommended V1 Delivery Target

Target:

**40–60 hours of engineering work**

Suggested sequence:

**Phase 1 — Product foundation**

* Design
* Architecture
* Database
* Navigation
* Theme

**Phase 2 — Core expense flow**

* Add
* Edit
* Delete
* Categories
* Transactions

**Phase 3 — Value**

* Dashboard
* Budget
* Monthly summary
* Insights

**Phase 4 — Production engineering**

* Security
* Testing
* CI/CD
* Crash monitoring
* Performance

**Phase 5 — Release**

* Store assets
* Closed testing
* Feedback
* Bug fixes
* Production release

The implementation should remain flexible enough to adjust based on real tester feedback rather than assuming that every planned feature is valuable.

---

# 44. Product Positioning

### Short description

**A simple personal expense tracker that helps you record spending quickly and stay aware of your monthly budget.**

### Core promise

**Know where your money goes.**

### Product personality

**Simple. Private. Fast. Practical.**

---

# Final Product Boundary

The first release is **not** trying to become a complete personal-finance ecosystem.

It is a polished, offline-first expense tracker built around one excellent experience:

> **Record spending quickly and understand it clearly.**

The product can then evolve based on actual usage rather than speculative features.
