# Database Schema

## Overview

Sanchay V1 uses **SQLite** as the local database.


The database is designed around a user-centric financial tracking model:

- A user can create and manage categories.
- A user can optionally record one total income amount per month.
- A user can record expenses.
- Each expense belongs to a category.
- Categories can be either system-defined or user-created.
- Soft deletion is supported for categories and expenses.
- Monetary values are stored as INTEGER in paise to avoid floating-point precision issues.
- Sanchay V1 supports Indian Rupees (INR) only.
- All dates and timestamps are stored as TEXT using the formats defined in this document.

---

## Entity Relationship Diagram

```text
┌──────────────────────┐
│ USERS                │
├──────────────────────┤
│ user_id PK     TEXT  │
│ username       TEXT  │
│ created_at     TS    │
└──────────┬───────────┘
           │
     ┌─────┴───────────────┐
     │                     │
     ▼                     ▼
┌─────────────────┐   ┌────────────────────┐
│ CATEGORIES      │   │ MONTHLY_INCOMES    │
├─────────────────┤   ├────────────────────┤
│ category_id PK  │   │ income_id PK TEXT  │
│ name            │   │ user_id FK         │
│ description     │   │ income_month TEXT  │
│ is_system       │   │ amount INTEGER     │
│ created_by FK   │   │ source             │
│ created_at      │   │ note               │
│ updated_at      │   │ created_at         │
│ deleted_at      │   │ updated_at         │
└────────┬────────┘   └────────────────────┘ 
         │
         ▼
┌─────────────────────────┐
│ EXPENSES                │
├─────────────────────────┤
│ expense_id PK TEXT      │
│ user_id FK              │
│ category_id FK          │
│ expense_date TEXT       │
│ amount INTEGER          │
│ payment_method          │
│ description             │
│ note                    │
│ created_at              │
│ updated_at              │
│ deleted_at              │
└─────────────────────────┘
```

---

# Tables

## 1. USERS

Stores application users.

### Columns

| Column       | Type      | Constraint | Description                         |
| ------------ | --------- | ---------- | ----------------------------------- |
| `user_id`    | TEXT      | PK         | Unique identifier for the user      |
| `username`   | TEXT      | NOT NULL   | User's display name                 |
| `created_at` | TEXT      | NOT NULL   | Timestamp when the user was created |

### SQL

```sql

CREATE TABLE users (
    user_id TEXT PRIMARY KEY,
    username TEXT NOT NULL,
    created_at TEXT NOT NULL
);

```

---

## 2. CATEGORIES

Stores expense categories.

Categories can either be predefined by the application (`is_system = 1`) or created by a user (`is_system = 0`).

### Columns

| Column        | Type      | Constraint           | Description                                      |
| ------------- | --------- | -------------------- | ------------------------------------------------ |
| `category_id` | TEXT      | PK                   | Unique category identifier                       |
| `name`        | TEXT      | NOT NULL             | Category name                                    |
| `description` | TEXT      | NULL                 | Optional category description                    |
| `is_system`   | INTEGER   | NOT NULL             | Indicates whether the category is system-defined |
| `created_by`  | TEXT      | FK → `users.user_id` | User who created the category                    |
| `created_at`  |  TEXT     | NOT NULL             | Category creation timestamp                   |
| `updated_at`  |  TEXT     | NOT NULL             | Last update timestamp                            |
| `deleted_at`  |  TEXT       | NULL                 | Soft-delete timestamp                            |

### SQL

```sql

CREATE TABLE categories (
    category_id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT,
    is_system INTEGER NOT NULL DEFAULT 0
        CHECK (is_system IN (0, 1)),
    created_by TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    deleted_at TEXT,

    FOREIGN KEY (created_by)
        REFERENCES users(user_id)
);

```

### Notes

* `is_system = 1` → predefined/system category.
* `is_system = 0` → user-created category.
* `deleted_at IS NULL` → active category.
* `deleted_at IS NOT NULL` → deleted category.
* System categories may have `created_by = NULL`.

---

## 3. MONTHLY_INCOMES

Stores income records associated with a user.

Each income record represents income received for a particular month.

Monthly income is optional. A month without recorded income has no corresponding row in monthly_incomes. If an income record exists, its amount must be positive. Each user can have at most one monthly income total per month.

### Columns

| Column         | Type      | Constraint           | Description                        |
| -------------- | --------- | -------------------- | ---------------------------------- |
| `income_id`    | TEXT      | PK                   | Unique income identifier           |
| `user_id`      | TEXT      | FK → `users.user_id` | User associated with the income    |
| `income_month` | TEXT      | NOT NULL             | Month associated with the income   |
| `amount`       | INTEGER   | NOT NULL             | Income amount stored as an integer |
| `source`       | TEXT      | NULL                 | Income source                      |
| `note`         | TEXT      | NULL                 | Optional note                      |
| `created_at`   |  TEXT     | NOT NULL             | Record creation timestamp          |
| `updated_at`   |  TEXT     | NOT NULL             | Last update timestamp              |

### SQL

```sql


CREATE TABLE monthly_incomes (
    income_id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    income_month TEXT NOT NULL
        CHECK (
            length(income_month) = 7
            AND income_month GLOB
                '[0-9][0-9][0-9][0-9]-[0-9][0-9]'
            AND substr(income_month, 6, 2)
                BETWEEN '01' AND '12'
        ),
    amount INTEGER NOT NULL CHECK (amount > 0),
    source TEXT,
    note TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,

    FOREIGN KEY (user_id)
        REFERENCES users(user_id),

    UNIQUE (user_id, income_month)
);

```

### Notes

`income_month` should use a consistent format:

```text
YYYY-MM
```

Example:

```text
2026-08
```

This makes monthly filtering and aggregation straightforward.

---

## 4. EXPENSES

Stores individual expense transactions.

Each expense belongs to a user and a category.

### Columns

| Column           | Type      | Constraint                    | Description                          |
| ---------------- | --------- | ----------------------------- | ------------------------------------ |
| `expense_id`     | TEXT      | PK                            | Unique expense identifier            |
| `user_id`        | TEXT      | FK → `users.user_id`          | User who recorded the expense        |
| `category_id`    | TEXT      | FK → `categories.category_id` | Category associated with the expense |
| `expense_date`   | DATE      | NOT NULL                      | Date when the expense occurred       |
| `amount`         | INTEGER   | NOT NULL                      | Expense amount stored as an integer  |
| `payment_method` | TEXT      | NULL                          | Method used for payment              |
| `description`    | TEXT      | NULL                          | Short description of the expense     |
| `note`           | TEXT      | NULL                          | Optional additional note             |
| `created_at`     |  TEXT       | NOT NULL                      | Record creation timestamp            |
| `updated_at`     |  TEXT       | NOT NULL                      | Last update timestamp                |
| `deleted_at`     |  TEXT       | NULL                          | Soft-delete timestamp                |

### SQL

```sql

CREATE TABLE expenses (
    expense_id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    category_id TEXT NOT NULL,
    expense_date TEXT NOT NULL
        CHECK (
            length(expense_date) = 10
            AND expense_date GLOB
                '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
        ),
    amount INTEGER NOT NULL CHECK (amount > 0),
    payment_method TEXT,
    description TEXT,
    note TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    deleted_at TEXT,

    FOREIGN KEY (user_id)
        REFERENCES users(user_id),

    FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
);

```

---

# Relationships

## USERS → CATEGORIES

**Relationship:** One-to-Many

```text
USER
  │
  └───< CATEGORIES
```

A user can create multiple categories.

`categories.created_by` references `users.user_id`.

System-defined categories can have a `NULL` `created_by`.

---

## USERS → MONTHLY_INCOMES


**Relationship:** One-to-Many

A user can have zero or more monthly income records.

Each record represents the user's total income for one month. A user can have at most one income record per month.

`monthly_incomes.user_id` references `users.user_id`.

A month without recorded income has no corresponding row in `monthly_incomes`.

---

## USERS → EXPENSES

**Relationship:** One-to-Many

```text
USER
  │
  └───< EXPENSES
```

A user can have multiple expense records.

`expenses.user_id` references `users.user_id`.

---

## CATEGORIES → EXPENSES

**Relationship:** One-to-Many

```text
CATEGORY
   │
   └───< EXPENSES
```

A category can be associated with multiple expenses.

Each expense belongs to one category.

`expenses.category_id` references `categories.category_id`.

---

# Data Type Conventions

## IDs

All primary keys use `TEXT`.

Example:

```text
user_id      → "usr_..."
category_id  → "cat_..."
income_id    → "inc_..."
expense_id   → "exp_..."
```

Using text IDs keeps the database independent of SQLite auto-increment behavior and makes future synchronization with Firebase/Firestore easier.

---


## Monetary Values

Sanchay V1 supports Indian Rupees (INR) only.

All monetary values are stored as INTEGER in paise
to avoid floating-point precision issues.

Example:

₹100.50 → 10050 paise

The application layer is responsible for formatting
stored values as INR when displaying amounts.

Multi-currency support and currency selection are
out of scope for V1. Currency localization can be
introduced in a future release.

---

## Dates

### Expense Date

Stored as:

```text
YYYY-MM-DD
```

Example:

```text
2026-08-19
```

### Income Month

Stored as:

```text
YYYY-MM
```

Example:

```text
2026-08
```

---


## Timestamps

The `created_at`, `updated_at`, and `deleted_at` columns represent timestamps.

All timestamps are stored as `TEXT` in UTC using the following format:

```text
YYYY-MM-DDTHH:MM:SSZ
```

Example:

```text
2026-08-19T09:30:00Z
```

- `created_at`: When the record was created.
- `updated_at`: When the record was last updated.
- `deleted_at`: When the record was soft-deleted; `NULL` means the record has not been deleted.

The application layer is responsible for generating and parsing timestamps consistently.


---

# Soft Deletion

The following tables support soft deletion:

* `categories`
* `expenses`

Instead of physically deleting a record:

```text
deleted_at = current timestamp
```

Active records:

```sql
WHERE deleted_at IS NULL
```

Deleted records:

```sql
WHERE deleted_at IS NOT NULL
```

This approach preserves historical data and makes future synchronization easier.

---


# SQLite Considerations

SQLite does not have dedicated `DATE` and `TIMESTAMP` storage classes.

Sanchay stores dates and timestamps as `TEXT` using the formats defined in this document.

- Expense dates use `YYYY-MM-DD`.
- Income months use `YYYY-MM`.
- Timestamps use UTC in `YYYY-MM-DDTHH:MM:SSZ` format.

For boolean values such as `is_system`, SQLite uses `INTEGER`:

```text
0 = false
1 = true
```

Foreign-key enforcement must be enabled for each database connection:

```sql
PRAGMA foreign_keys = ON;
```

All monetary values are stored as integer paise. For example, ₹100.50 is stored as `10050`.

---

# Recommended Indexes

Indexes should be added to columns frequently used for filtering and relationships.

```sql

CREATE INDEX idx_categories_created_by
ON categories(created_by);

CREATE INDEX idx_expenses_user_id
ON expenses(user_id);

CREATE INDEX idx_expenses_category_id
ON expenses(category_id);

CREATE INDEX idx_expenses_date
ON expenses(user_id, expense_date);

```

For active records, queries can additionally filter using:

```sql
deleted_at IS NULL
```

---

# Schema Design Decisions

| Decision          | Choice                    | Reason                                        |
| ----------------- | ------------------------- | --------------------------------------------- |
| Database          | SQLite                    | Simple local-first V1 implementation          |
| Primary Keys      | TEXT                      | Avoid dependency on SQLite auto-increment IDs |
| Money             | INTEGER in paise          | Avoid floating-point precision issues; V1 supports INR only |
| Income Period     | `YYYY-MM` TEXT            | Simple monthly aggregation                    |
| Expense Date      | `YYYY-MM-DD`              | Simple date filtering                         |
| Timestamps        | UTC `TEXT`                | SQLite-compatible and easy to serialize       |
| Category Deletion | Soft delete               | Preserve historical expense references        |
| Expense Deletion  | Soft delete               | Preserve transaction history                  |
| System Categories | `is_system` flag          | Distinguish predefined and user categories    |
| Foreign Keys      | Enabled                   | Maintain relational integrity                 |

---

# Future Firebase Migration

The V1 schema is intentionally structured so that it can later be mapped to Firebase/Firestore.

The logical entities are:

```text
users
categories
monthly_incomes
expenses
```

The SQLite relationships can later be represented using document references or IDs in Firestore.

For example:

```text
users/{userId}
categories/{categoryId}
monthly_incomes/{incomeId}
expenses/{expenseId}
```

The use of stable `TEXT` IDs and explicit `user_id` references helps keep the application/domain layer independent from the underlying database implementation.

The migration from SQLite to Firebase should therefore primarily affect the **data layer/repository implementation**, rather than the application's domain and presentation layers.

---

# Schema Versioning

Database schema changes should be versioned through SQLite migrations.

Example:

```text
v1 → Initial schema
v2 → Add payment method options
v3 → Add recurring expenses
...
```

Schema migrations should be handled separately from the domain models so future database changes do not require unnecessary changes throughout the application.
