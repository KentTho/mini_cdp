# PHASE 1B SQL LEARNING AUDIT REPORT

## 1. Context Recap
The user has created draft implementations for `sql/schema.sql` and `sql/seed.sql`. However, because this is a learning-focused project designed for a Technical Customer Support Executive / CDP Implementation Fresher role, a thorough learning audit is required to inspect syntax, correctness, design constraints, and data realism before any execution happens. This report highlights key issues and asks the student to manually solve and execute them rather than relying on automated AI code changes.

## 2. Safety Check
- **Current directory**: `e:\Java_Backend\Antomi\mini-cdp-retail-fnb`
- **Git status summary**: This folder is NOT currently a git repository. No unexpected modified tracked files exist outside the workspace.

## 3. Files Inspected
- [sql/schema.sql](file:///e:/Java_Backend/Antomi/mini-cdp-retail-fnb/sql/schema.sql)
- [sql/seed.sql](file:///e:/Java_Backend/Antomi/mini-cdp-retail-fnb/sql/seed.sql)
- [docs/02_DATABASE_DESIGN.md](file:///e:/Java_Backend/Antomi/mini-cdp-retail-fnb/docs/02_DATABASE_DESIGN.md)
- [docs/reports/PHASE_1A_SQL_TASK_SETUP_REPORT.md](file:///e:/Java_Backend/Antomi/mini-cdp-retail-fnb/docs/reports/PHASE_1A_SQL_TASK_SETUP_REPORT.md)
- [README.md](file:///e:/Java_Backend/Antomi/mini-cdp-retail-fnb/README.md)

---

## 4. schema.sql Audit

### Table 1: `customers`
* **Purpose**: Store customer identity, contact information, and demographics.
* **Current Status**: Needs significant syntax and semantic corrections.
* **Strengths**: Contains all requested columns (id, full_name, phone, email, gender, birthday, city, created_at, updated_at).
* **Issues / Missing Parts**:
  1. **Invalid Data Type**: `full_name string not null` uses `string`, which is not a valid PostgreSQL data type (use `VARCHAR` or `TEXT`).
  2. **Invalid Date Type**: `birthday datetime` uses `datetime`, which is not a native PostgreSQL type (use `DATE` or `TIMESTAMP`).
  3. **Strict Constraints Mismatch**: `phone` and `email` are marked `not null`, violating the requirement that phone/email may be missing in real CDP ingestion.
  4. **Syntax Error**: Trailing comma at the end of the column list (`updated_at datetime not null,`) before the closing parenthesis.
* **Student Learning Notes**: Learn the difference between SQL Server/MySQL types (`datetime`, `string`) and PostgreSQL native types (`timestamp`, `varchar`, `text`).
* **Classification**: `NEEDS_REVIEW`

### Table 2: `orders`
* **Purpose**: Track customer transactions across sales channels (POS, Website, App).
* **Current Status**: Contains duplicate column definitions and severe syntax errors.
* **Strengths**: Successfully includes constraints like `total_amount > 0` and channel checks.
* **Issues / Missing Parts**:
  1. **Invalid Data Type**: `order_date datetime` and `created_at datetime` use non-PostgreSQL `datetime`.
  2. **Constraint Syntax Error**: `created_at default current_timestamp` and `updated_at default current_timestamp` are defined in the constraints block, but `updated_at` is not even defined in the column list above!
  3. **Duplicate Columns**: `created_at` is defined twice (once as `created_at datetime not null` and again at the bottom constraint block).
  4. **Trailing Comma**: Trailing comma in the constraints block before the closing parenthesis.
* **Student Learning Notes**: Column defaults must be declared as part of the column definition line in PostgreSQL, not as separate stand-alone constraints at the bottom.
* **Classification**: `NEEDS_REVIEW`

### Table 3: `events`
* **Purpose**: Capture user interaction events on Website and App.
* **Current Status**: Contains syntax errors and strictness mismatches.
* **Strengths**: Includes constraints for `event_name` and `event_source` values.
* **Issues / Missing Parts**:
  1. **Column Naming Mismatch**: The column is called `customers_id` (plural) instead of the standard `customer_id`.
  2. **Nullable Mismatch**: `customers_id int not null` forces all events to belong to logged-in customers. In a CDP, anonymous tracking is crucial, meaning `customer_id` MUST be nullable (`NULL`) when a user is not logged in.
  3. **Invalid Date Type**: `event_time datetime` and `created_at datetime` use non-PostgreSQL `datetime`.
  4. **Syntax / Duplicate Errors**: Same default timestamp constraints syntax errors as the `orders` table (duplicate `created_at` definition and stand-alone `updated_at` default statement).
* **Student Learning Notes**: Real-world CDPs collect millions of events from anonymous users (using `anonymous_id`) before they sign up or log in. Therefore, the relation to the `customers` table must allow `NULL` values.
* **Classification**: `NEEDS_REVIEW`

### Table 4: `segments`
* **Purpose**: Store segments created by marketing teams or system rules.
* **Current Status**: Needs review for date types and trailing commas.
* **Strengths**: Simple structure.
* **Issues / Missing Parts**:
  1. **Invalid Date Type**: `created_at datetime` and `updated_at datetime` use `datetime` instead of `timestamp`.
  2. **Syntax Error**: Trailing comma on `updated_at` column.
* **Classification**: `NEEDS_REVIEW`

### Table 5: `campaigns`
* **Purpose**: Track marketing campaigns targeting specific segments.
* **Current Status**: Missing relational reference to the segments table.
* **Strengths**: Contains campaign details.
* **Issues / Missing Parts**:
  1. **Relationship Missing**: Relies on `segment_name varchar(50)` instead of referencing `segments(id)` via a foreign key (e.g. `segment_id int references segments(id)`).
  2. **Missing Constraints**: No check constraints enforcing the allowed values for `channel` (Email, SMS, Zalo, Push) and `status` (Draft, Scheduled, Sent, Cancelled).
  3. **Invalid Date Type**: `created_at datetime` and `updated_at datetime` use `datetime`.
* **Classification**: `NEEDS_REVIEW`

---

## 5. seed.sql Audit

### Required Seed Cases Review

| Case # | Target Case | Present / Missing | Evidence from seed.sql | Student Action Needed |
| :--- | :--- | :--- | :--- | :--- |
| **1** | High-value customer (> 5M VND) | **Incorrect Distribution** | All 10 customers have multiple orders on `2022-01-01` totaling over 5,000,000 VND (e.g., Customer 1 has orders ORD001 & ORD011 totaling 12M VND). | Change order amounts so that only a subset of customers exceed 5M VND, while others remain low-value. |
| **2** | Inactive customer (no orders in 60 days) | **Missing / Broken** | Every customer in the dataset has orders, and all orders are dated `2022-01-01`. Because every customer has orders, and all of them are 4+ years ago, *all* customers are inactive, making it impossible to separate active vs. inactive. | Adjust date values so some customers have orders in the last 30 days (active) and others have none in the last 60 days (inactive). |
| **3** | Cart abandoner (add_to_cart but no purchase) | **Missing / Broken** | Every single customer in the dataset has exactly 2 orders. This means no customer has "abandoned" a cart without purchasing, as they all bought items. | Add at least one customer profile with `add_to_cart` events but absolutely `0` orders. |
| **4** | New customer (created in last 30 days) | **Missing / Broken** | All customers have `created_at` set to `'2022-01-01'`. No customer is "new" relative to the current date. | Use dynamic relative dates (e.g., `CURRENT_DATE - INTERVAL '15 days'`) or very recent calendar dates for new customers. |
| **5** | Birthday-month customer (current month) | **Missing / Broken** | All customer birthdays are set to January (`1990-01-01`, `1991-01-01`, etc.). If today is not January, no birthday-month segmentation will match. | Distribute birthdays across different months, and ensure at least one matches the current calendar month. |
| **6** | Customer missing email | **Missing** | All 10 customer records contain valid emails (e.g., `nguyenvana@example.com`). | Modify at least one customer to have a `NULL` email. |
| **7** | Customer missing phone | **Missing** | All 10 customer records contain valid phone numbers. | Modify at least one customer to have a `NULL` phone number. |
| **8** | Duplicate phone customers | **Missing** | All phone numbers are sequentially generated and unique (`0123456789` to `0123456798`). | Edit at least two customers to share the exact same phone number. |

### Critical Execution Errors in `seed.sql`
1. **Invalid Syntax (CTEs instead of Inserts)**: The script defines data using Common Table Expressions (`WITH customers(...) AS (values (...))`) but never executes a trailing `INSERT INTO ... SELECT` query. This code will fail to execute entirely.
2. **MSSQL/Oracle Unicode Prefixes**: The script uses `N'Nguyễn Văn A'` prefixes. In PostgreSQL, standard single quotes support Unicode (UTF-8) directly; the `N` prefix is redundant and can cause errors.
3. **Invalid MSSQL/Access Functions**: The `segments` and `campaigns` definitions in `seed.sql` use SQL Server functions like `DATEADD(day, -60, GETDATE())` and `MONTH(birthday) = MONTH(GETDATE())`. These will fail in PostgreSQL (which uses `CURRENT_DATE - INTERVAL '60 days'` and `EXTRACT(MONTH FROM birthday) = EXTRACT(MONTH FROM CURRENT_DATE)`).
4. **Column Count Mismatches**:
   - In `campaigns`, the column list lists 7 columns: `(id, customer_id, segment_id, name, description, created_at, updated_at)`. However, the provided values have only 5 items.
   - The campaigns data inserted is a duplicate copy of the segments text (e.g., trying to put SQL queries inside the campaign table).

---

## 6. Data Modeling Risks

1. **Strict Constraints Blocking Practice**: Placing `NOT NULL` on `phone` and `email` prevents the system from storing incomplete profiles. A major support case in CDPs is resolving profiles that have *either* a phone or email but not both.
2. **Lack of Enums/Check Constraints on Campaigns**: Without enforcing campaign channels (SMS, Email, Zalo, Push) and status (Draft, Scheduled, Sent, Cancelled) at the database schema level, invalid data can be seeded or inserted later by API calls, causing runtime application errors.
3. **Static Seeding vs. Date Queries**: Hardcoding `'2022-01-01'` for order dates means that standard dynamic queries like `order_date >= CURRENT_DATE - INTERVAL '30 days'` will return 0 rows. Seeding should use PostgreSQL interval math (e.g., `NOW() - INTERVAL '10 days'`) so the practice queries remain dynamic and functional at any point in the future.

---

## 7. Student Must Explain Manually
*Please write down your answers to these questions in the [docs/SQL_STUDENT_WORKSHEET.md](file:///e:/Java_Backend/Antomi/mini-cdp-retail-fnb/docs/SQL_STUDENT_WORKSHEET.md) worksheet.*

1. What is the purpose of the `customers` table?
2. Why should `orders.customer_id` reference `customers.id`?
3. Why should `order_code` be unique?
4. Why must `total_amount` be greater than 0?
5. Why can `events.customer_id` be NULL?
6. What is the difference between `customer_id` and `anonymous_id` in `events`?
7. Why do we need `event_name` constraints?
8. Why is duplicate phone a data quality issue in CDP?
9. Why do we intentionally allow duplicate phone in Phase 1?
10. How does seed data support high-value customer segmentation?
11. How does seed data support inactive customer segmentation?
12. How does seed data support cart abandoner segmentation?
13. How does seed data support campaign setup later?

---

## 8. What Was Not Changed
- No SQL scripts in `sql/schema.sql` or `sql/seed.sql` were rewritten.
- No syntax errors were corrected automatically.
- No database migrations or docker scripts were run.
- No FastAPI business logic was created.

---

## 9. Manual Next Steps
1. Open the [docs/SQL_STUDENT_WORKSHEET.md](file:///e:/Java_Backend/Antomi/mini-cdp-retail-fnb/docs/SQL_STUDENT_WORKSHEET.md) and fill in the questions.
2. Review the syntax issues flagged in the `schema.sql` and correct them to valid PostgreSQL syntax.
3. Review the structural logic and data issues in `seed.sql`, rewrite them using standard `INSERT INTO ... VALUES` statements, and fix dates to use relative PostgreSQL calculations.
4. Run the schema and seed scripts in a local PostgreSQL instance (via Docker Compose) to confirm they execute without errors.
5. Send the worksheet and completed SQL scripts back for verification.

---

## 10. Next Recommended Phase
**PHASE 1B-B — Manual SQL Execution and Error Review**

## 11. Current State Classification
**PHASE_1B_SQL_NEEDS_MANUAL_FIXES_BEFORE_EXECUTION**
