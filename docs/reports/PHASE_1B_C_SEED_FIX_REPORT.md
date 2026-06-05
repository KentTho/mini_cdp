# PHASE 1B-C SEED FIX REPORT

## 1. Goal
The goal of this phase is to rewrite `sql/seed.sql` using standard, PostgreSQL-compatible syntax with relative date values and highly specific test profiles to support CDP segmentation and data quality checking practice.

## 2. Safety Check
- **Current directory**: `e:\Java_Backend\Antomi\mini-cdp-retail-fnb`
- **Git status summary**: The workspace is not currently initialized as a git repository. No unexpected modified tracked files exist outside the project scope. Safe to proceed.

## 3. Files Inspected
- [sql/schema.sql](file:///e:/Java_Backend/Antomi/mini-cdp-retail-fnb/sql/schema.sql)
- [sql/seed.sql](file:///e:/Java_Backend/Antomi/mini-cdp-retail-fnb/sql/seed.sql)
- [docs/02_DATABASE_DESIGN.md](file:///e:/Java_Backend/Antomi/mini-cdp-retail-fnb/docs/02_DATABASE_DESIGN.md)

## 4. Files Changed
- [sql/seed.sql](file:///e:/Java_Backend/Antomi/mini-cdp-retail-fnb/sql/seed.sql) (Rewritten with PostgreSQL-compliant inserts and relative interval logic)

## 5. Seed Data Design
We created exactly 10 customer records representing distinct, concrete test cases for database queries and marketing campaign segmentation:

1. **Customer 1 (`Nguyen Minh Anh`)**: High-value test case. Has 4 orders totaling **6,400,000 VND**, exceeding the 5,000,000 VND threshold.
2. **Customer 2 (`Tran Van Binh`)**: Inactive test case. Has only old orders (> 100 days ago) and no activity in the last 60 days.
3. **Customer 3 (`Le Hoang Nam`)**: Cart abandoner test case. Has an active session with `add_to_cart` for brown sugar milk tea, but possesses exactly 0 orders and 0 purchase events.
4. **Customer 4 (`Pham Gia Han`)**: New customer test case. Account created 10 days ago (within the 30-day window).
5. **Customer 5 (`Vo Thanh Lam`)**: Birthday-month test case. Birthday is set to **May 12th** (matches current month, May).
6. **Customer 6 (`Dang Minh Chau`)**: Missing email case. Email is set to `NULL` to test contact-ability data health checks.
7. **Customer 7 (`Bui Quoc Huy`)**: Missing phone case. Phone is set to `NULL` to test SMS validation checks.
8. **Customer 8 (`Hoang Bao Ngoc`)**: Duplicate phone case 1 (Phone: `'0901999999'`).
9. **Customer 9 (`Phan Duc Khang`)**: Duplicate phone case 2 (Phone: `'0901999999'`).
10. **Customer 10 (`Nguyen An Nhien`)**: Normal baseline customer (regular recency, frequency, and monetary values).

## 6. Business Cases Supported
- **High-Value Segmentation**: Total spending aggregation (`SUM(total_amount)`) will correctly isolate Customer 1.
- **Inactive Segmentation**: Customer 2 is isolated via `NOT EXISTS` or outer joins checking for orders in the last 60 days.
- **Cart Abandoners**: Customer 3 is isolated by checking for customers with `add_to_cart` events who have no `purchase` events and no orders.
- **New Customer Cohort**: Identified via `created_at >= NOW() - INTERVAL '30 days'` (Customer 4 and Customer 10).
- **Birthday Campaigning**: Customer 5 is identified using `EXTRACT(MONTH FROM birthday) = EXTRACT(MONTH FROM CURRENT_DATE)` in May.
- **Data Quality Ingestion Checks**:
  - `email IS NULL` finds Customer 6.
  - `phone IS NULL` finds Customer 7.
  - Duplicate phone check finds Customer 8 & 9.
  - Anonymous tracking events (where `customer_id` is `NULL` but `anonymous_id` is present) verify that behavioral data can be collected before registration.

## 7. Verification Instructions

### Step 1: Fix Schema Columns Mismatch
> [!WARNING]
> There is a column consistency issue in `schema.sql` preventing fresh runs:
> - `orders` defines the column as `customers_id` (plural) but the foreign key references `customer_id` (singular), causing a database creation crash.
> - `seed.sql` uses standard clean names (`customer_id` for both `orders` and `events`).
>
> **Action**: Edit your `schema.sql` to rename `customers_id` to `customer_id` in both the `orders` and `events` tables, then run `schema.sql`.

### Step 2: Running Scripts in PostgreSQL
Run these terminal commands:
```bash
# 1. Run schema definition
psql -h localhost -p 5432 -U admin -d mini_cdp_db -f sql/schema.sql

# 2. Run seed script
psql -h localhost -p 5432 -U admin -d mini_cdp_db -f sql/seed.sql
```

### Step 3: Count Queries for Verification
Verify the rows are correctly inserted:
```sql
SELECT 'customers' AS table_name, COUNT(*) FROM customers UNION ALL
SELECT 'orders', COUNT(*) FROM orders UNION ALL
SELECT 'events', COUNT(*) FROM events UNION ALL
SELECT 'segments', COUNT(*) FROM segments UNION ALL
SELECT 'campaigns', COUNT(*) FROM campaigns;
```
Expected output counts:
- `customers`: 10 rows
- `orders`: 20 rows
- `events`: 41 rows
- `segments`: 5 rows
- `campaigns`: 3 rows

## 8. What Was Not Implemented
- No SQL queries inside `segmentation_queries.sql` yet.
- No SQL queries inside `data_quality_checks.sql` yet.
- No backend code, migrations, or API routes.

## 9. Next Recommended Phase
**PHASE 1C — Segmentation Query Practice**

## 10. Current State Classification
**PHASE_1B_SEED_BLOCKED_BY_SCHEMA**
*(Reason: The schema table column names need to be changed to singular `customer_id` to match both standard relational practices and our PostgreSQL-compatible seed inserts).*
