# Sanchay — Database Schema

## 1. Purpose

This document defines the database schema for **Sanchay**, a personal expense and income tracking application.

It documents the tables, fields, relationships, constraints, and data ownership represented in the database schema diagram.

The current schema consists of four primary tables:

* `users`
* `categories`
* `expenses`
* `monthly_incomes`

---

## 2. Database Overview

The database follows a user-centric structure where financial records are associated with an application user.

```text
users
 ├── monthly_incomes
 ├── expenses
 │    └── categories
 └── categories
```

### High-level relationships

* A user can have multiple monthly income records.
* A user can create/own multiple categories.
* A user can have multiple expense records.
* Each expense belongs to a category.
* Categories can be either system-defined or user-created.
* System categories have no associated `created_by` user.
* User-created categories are associated with the user who created them.

---

## 3. Tables

### 3.1 `users`

Stores the core application user information.

#### Table Structure

| Column       | Type      | Constraints | Description                         |
| ------------ | --------- | ----------- | ----------------------------------- |
| `user_id`    | Integer   | Primary Key | Unique identifier for the user      |
| `username`   | Varchar   | Unique      | Unique username                     |
| `created_at` | Timestamp | Not Null    | Timestamp when the user was created |

#### Responsibilities

The `users` table acts as the parent entity for user-owned financial data.

A user can:

* Have multiple monthly income records
* Own/create multiple categories
* Record multiple expenses

---

### 3.2 `categories`

Stores expense categories used to classify expenses.

Categories can be either system-defined or user-created.

#### Table Structure

| Column        | Type      | Constraints                     | Description                                                  |
| ------------- | --------- | ------------------------------- | ------------------------------------------------------------ |
| `category_id` | Integer   | Primary Key                     | Unique identifier for the category                           |
| `name`        | Varchar   | Unique within application scope | Category name                                                |
| `description` | Varchar   | Nullable                        | Optional description of the category                         |
| `is_system`   | Boolean   | Not Null                        | Indicates whether the category is a built-in system category |
| `created_by`  | Integer   | Nullable, Foreign Key           | User who created the category; `NULL` for system categories  |
| `created_at`  | Timestamp | Not Null                        | Timestamp when the category was created                      |
| `updated_at`  | Timestamp | Not Null                        | Timestamp when the category was last updated                 |
| `deleted_at`  | Timestamp | Nullable                        | Timestamp for soft deletion; `NULL` when active              |

#### Category Types

**System category**

```text
is_system = true
created_by = NULL
```

System categories are predefined by the application and are not associated with an individual user.

**User-created category**

```text
is_system = false
created_by = <user_id>
```

User-created categories are associated with the user who created them.

#### Soft Deletion

The `deleted_at` field supports soft deletion.

```text
deleted_at = NULL
    → Active category

deleted_at = timestamp
    → Soft-deleted category
```

---

### 3.3 `expenses`

Stores individual expense records.

#### Table Structure

| Column           | Type      | Constraints | Description                                     |
| ---------------- | --------- | ----------- | ----------------------------------------------- |
| `expense_id`     | Integer   | Primary Key | Unique identifier for the expense               |
| `user_id`        | Integer   | Foreign Key | User who recorded the expense                   |
| `category_id`    | Integer   | Foreign Key | Category used to classify the expense           |
| `expense_date`   | Date      | Not Null    | Date on which the expense occurred              |
| `amount`         | Decimal   | Not Null    | Monetary value of the expense                   |
| `payment_method` | Varchar   | Nullable*   | Method used to make the payment                 |
| `description`    | Varchar   | Nullable    | Optional description of the expense             |
| `note`           | Varchar   | Nullable    | Optional additional note                        |
| `created_at`     | Timestamp | Not Null    | Timestamp when the expense was created          |
| `updated_at`     | Timestamp | Not Null    | Timestamp when the expense was last updated     |
| `deleted_at`     | Timestamp | Nullable    | Timestamp for soft deletion; `NULL` when active |

> **Note:** `payment_method` is currently nullable according to the schema design and is marked as a field that may become mandatory in a future version.

#### Responsibilities

Each expense:

* Belongs to one user.
* Is classified under one category.
* Contains an amount and expense date.
* May optionally contain payment method, description, and notes.
* Supports soft deletion through `deleted_at`.

---

### 3.4 `monthly_incomes`

Stores monthly income records for users.

#### Table Structure

| Column         | Type      | Constraints | Description                                |
| -------------- | --------- | ----------- | ------------------------------------------ |
| `income_id`    | Integer   | Primary Key | Unique identifier for the income record    |
| `user_id`      | Integer   | Foreign Key | User associated with the income            |
| `income_month` | Date      | Not Null    | Month associated with the income           |
| `amount`       | Decimal   | Not Null    | Income amount                              |
| `source`       | Varchar   | Nullable    | Source of the income                       |
| `note`         | Varchar   | Nullable    | Optional note                              |
| `created_at`   | Timestamp | Not Null    | Timestamp when the record was created      |
| `updated_at`   | Timestamp | Not Null    | Timestamp when the record was last updated |

#### Responsibilities

The `monthly_incomes` table represents income recorded on a monthly basis.

Each income record belongs to one user.

---

## 4. Relationships

### 4.1 User → Monthly Income

```text
users (1) ──────────── (N) monthly_incomes
```

A user can have multiple monthly income records.

**Foreign Key:**

```text
monthly_incomes.user_id → users.user_id
```

---

### 4.2 User → Expenses

```text
users (1) ──────────── (N) expenses
```

A user can record multiple expenses.

**Foreign Key:**

```text
expenses.user_id → users.user_id
```

---

### 4.3 User → Categories

```text
users (1) ──────────── (N) categories
```

A user can create/own multiple categories.

**Foreign Key:**

```text
categories.created_by → users.user_id
```

`created_by` is nullable because system categories are not created by an individual user.

---

### 4.4 Category → Expenses

```text
categories (1) ─────── (N) expenses
```

A category can be associated with multiple expenses.

Each expense belongs to a category.

**Foreign Key:**

```text
expenses.category_id → categories.category_id
```

---

## 5. Entity Relationship Summary

```text
                         ┌─────────────────┐
                         │      users      │
                         ├─────────────────┤
                         │ PK user_id      │
                         │ UK username     │
                         │ created_at      │
                         └────────┬────────┘
                                  │
                    ┌─────────────┼──────────────┐
                    │             │              │
                    │ 1:N         │ 1:N          │ 1:N
                    ▼             ▼              ▼
          ┌────────────────┐  ┌────────────┐  ┌─────────────────┐
          │ monthly_       │  │ categories │  │    expenses     │
          │ incomes        │  ├────────────┤  ├─────────────────┤
          ├────────────────┤  │ PK category│  │ PK expense_id   │
          │ PK income_id   │  │    _id     │  │ FK user_id      │
          │ FK user_id     │  │ FK created │  │ FK category_id  │
          │ income_month   │  │    _by     │  │ expense_date    │
          │ amount         │  │ name       │  │ amount          │
          │ source         │  │ is_system  │  │ payment_method  │
          │ note           │  │ ...        │  │ ...             │
          │ created_at     │  └──────┬─────┘  └────────┬────────┘
          │ updated_at     │         │                 │
          └────────────────┘         │ 1:N             │
                                     └─────────────────┘
```

For the complete visual representation, refer to [`schema-diagram.png`](./schema-diagram.png).

---

## 6. Controlled Values

### `categories.is_system`

| Value   | Meaning                  |
| ------- | ------------------------ |
| `true`  | Built-in/system category |
| `false` | User-created category    |

### `categories.created_by`

| Value     | Meaning                                |
| --------- | -------------------------------------- |
| `NULL`    | System category                        |
| `user_id` | Category created by the specified user |

### `expenses.deleted_at` / `categories.deleted_at`

| Value     | Meaning                      |
| --------- | ---------------------------- |
| `NULL`    | Record is active             |
| Timestamp | Record has been soft-deleted |

---

## 7. Data Ownership

User-owned financial data is associated with the owning user through `user_id`.

The ownership model is:

```text
User
 │
 ├── Monthly Income
 │
 ├── Expense
 │     └── Category
 │
 └── User-created Category
```

This structure allows application-level access control to restrict financial records to their respective users.

---

## 8. Soft Deletion

The schema uses soft deletion for categories and expenses.

Instead of permanently removing a record:

```text
deleted_at = current timestamp
```

is stored.

An active record has:

```text
deleted_at = NULL
```

Application queries should generally exclude records where `deleted_at` is not `NULL` unless deleted records are explicitly required.

---

## 9. Schema Design Considerations

### Monetary Values

Financial amounts are represented using the `Decimal` data type rather than floating-point values to avoid floating-point precision issues when storing monetary values.

### Timestamps

`created_at` and `updated_at` provide audit information and allow records to be tracked over time.

### Nullable Fields

Optional user-provided information such as `source`, `note`, `description`, and `payment_method` is represented using nullable fields.

### Category Extensibility

The category model supports both:

* Application-defined system categories
* User-created custom categories

This allows the default category set to evolve while still supporting user customization.

---

## 10. Schema Evolution

This document represents the current database schema version.

Any structural database changes should be reflected in:

1. The database schema diagram
2. This `schema.md` document
3. Corresponding Dart domain entities/models
4. Repository/data-source implementations
5. Database migration or deployment configuration, where applicable

Schema changes should be reviewed before being introduced to production data.

---

## 11. Source of Truth

The following artifacts together document the database design:

```text
docs/database/
├── schema.md              # Written schema documentation
├── schema-diagram.png     # Visual database schema
└── schema.drawio          # Editable diagram source
```

`schema.md` documents the database contract, while the diagram provides a visual representation of the relationships between entities.
