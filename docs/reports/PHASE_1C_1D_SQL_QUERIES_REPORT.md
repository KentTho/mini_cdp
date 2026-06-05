# PHASE 1C + 1D SQL QUERIES REPORT

_Date: 2026-06-05_

## 1. Goal
This phase implements and verifies the SQL portfolio of the Mini CDP project:
- **Phase 1C — Segmentation queries** (`sql/segmentation_queries.sql`): turn raw
  customer/order/event data into reusable marketing audiences.
- **Phase 1D — Data quality checks** (`sql/data_quality_checks.sql`): diagnostic SQL
  a CDP support/implementation engineer runs to explain wrong audience counts and to
  catch bad data from POS / Website / App integrations.

The aim is to demonstrate SQL ability, CDP concepts (segmentation, event tracking,
campaign targeting, identity resolution), and a support-troubleshooting mindset.

## 2. Safety Check
- **Current directory**: `E:\Java_Backend\Antomi\mini-cdp-retail-fnb`
- **Git status**: Not a git repository (`fatal: not a git repository`). All work is
  inside the project folder, so it was safe to proceed. No git commands were run.

## 3. Files Inspected
- `sql/schema.sql`
- `sql/seed.sql`
- `sql/segmentation_queries.sql`
- `sql/data_quality_checks.sql`
- `docs/04_SQL_SEGMENTATION_QUERIES.md`
- `docs/05_DATA_QUALITY_CHECKS.md`
- `docs/reports/PHASE_1B_C_SEED_FIX_REPORT.md`
- (config only, for DB credentials) `.env.example`, `docker-compose.yml`

No backend Python files were inspected or modified.

## 4. Files Changed
- `sql/segmentation_queries.sql` — replaced the broken draft (it contained stray
  Markdown code fences and an unfinished query) with 5 complete, commented queries.
- `sql/data_quality_checks.sql` — implemented 7 complete, commented checks.
- `docs/reports/PHASE_1C_1D_SQL_QUERIES_REPORT.md` — this report (new).

`sql/schema.sql` and `sql/seed.sql` were **NOT changed** (out of allowed scope).

## 5. CRITICAL ISSUE FOUND — schema.sql does not run (ACTION REQUIRED)
This was confirmed by actually executing the script:

```
psql:sql/schema.sql:68: ERROR: column "customer_id" referenced in
foreign key constraint does not exist
```

Root cause in `sql/schema.sql`:
- The `orders` table declares its column as **`customers_id`** (plural, line 58) but
  then adds a separate `FOREIGN KEY (customer_id) ...` clause (line 66) referencing a
  column that does not exist → **schema creation aborts**; `orders`, `events`,
  `segments`, `campaigns` are never created.
- Naming is also inconsistent across files:
  - `orders` column = `customers_id`, but `seed.sql` orders insert uses `customer_id`.
  - `events` column = `customers_id`, and `seed.sql` events insert uses `customers_id`.
  - The documented design (`docs/02`) and TODO comments use canonical **`customer_id`**.

**Required fix (one-time, by the project owner) in `sql/schema.sql`:**
1. `orders`: rename column `customers_id` → `customer_id` and delete the redundant
   `FOREIGN KEY (customer_id) references customers(id)` line (the inline
   `references customers(id)` already covers it).
2. `events`: rename column `customers_id` → `customer_id` (and the matching FK line).
3. In `sql/seed.sql`, change the `events` insert column list from `customers_id` →
   `customer_id` so it matches.

The delivered query files assume this canonical `customer_id` naming and say so in
their header comments.

## 6. Database Verification (ACTUALLY RUN)
Because the repo `schema.sql` aborts, it could not be run directly. To verify the
queries against real data **without editing the repo files**, a corrected throwaway
copy of schema + seed (canonical `customer_id`, identical data) was loaded into the
local `mini_cdp_db` and the delivered query files were run unchanged against it.

Environment: PostgreSQL 17.6, `localhost:5432`, db `mini_cdp_db`, user `admin`.

Row counts — **all match expected**:

| table     | count | expected |
|-----------|-------|----------|
| customers | 10    | 10       |
| orders    | 20    | 20       |
| events    | 41    | 41       |
| segments  | 5     | 5        |
| campaigns | 3     | 3        |

To reproduce locally after applying the Section 5 fix:
```bash
psql -h localhost -p 5432 -U admin -d mini_cdp_db -f sql/schema.sql
psql -h localhost -p 5432 -U admin -d mini_cdp_db -f sql/seed.sql
psql -h localhost -p 5432 -U admin -d mini_cdp_db -f sql/segmentation_queries.sql
psql -h localhost -p 5432 -U admin -d mini_cdp_db -f sql/data_quality_checks.sql
```
(DB password for this project is in `.env.example`: `123456`.)

## 7. Segmentation Queries Implemented (all verified)

| # | Query | Business purpose | SQL concepts | Expected → Actual result |
|---|-------|------------------|--------------|--------------------------|
| 1 | High-value customers | VIP loyalty targeting (spend > 5,000,000 VND) | JOIN, GROUP BY, SUM, HAVING | Nguyen Minh Anh, 6,400,000 → **✔ matched** |
| 2 | Inactive customers | Win-back (no order in 60 days / ever) | LEFT JOIN, MAX, GROUP BY, HAVING, INTERVAL, NULL | Tran Van Binh + Le Hoang Nam → **✔ matched** |
| 3 | Cart abandoners | Cart-reminder campaign | EXISTS + NOT EXISTS (correlated per customer) | Le Hoang Nam → **✔ matched** |
| 4 | Birthday-month customers | Birthday voucher | EXTRACT(MONTH), CURRENT_DATE | Vo Thanh Lam (May only). Run in June → **0 rows, correct** |
| 5 | New customers | Welcome/onboarding (last 30 days) | created_at, CURRENT_DATE, INTERVAL | Pham Gia Han (+ Nguyen An Nhien, boundary) → **✔ matched** |

> Query 4 note: the seed birthday is a fixed **May** date. Today is **June**, so the
> query correctly returns 0 rows. A month-independent demo query is included
> (commented) in the file to prove the logic.

## 8. Data Quality Checks Implemented (all verified)

| # | Check | Why it matters | Expected → Actual result |
|---|-------|----------------|--------------------------|
| 1 | Missing email | Email campaigns silently skip them | Customer 6 (Dang Minh Chau) → **✔** |
| 2 | Missing phone | SMS/Zalo cannot reach them | Customer 7 (Bui Quoc Huy) → **✔** |
| 3 | Duplicate phone (+ detail) | Same person created twice; golden-record/identity resolution | 0901999999 ×2 → Customers 8 & 9 → **✔** |
| 4 | Anonymous events | Pre-login tracking is working (front-end SDK health) | 12 rows, anon_001..006 → **✔** |
| 5 | Customers without orders | Activation targeting + import validation | Le Hoang Nam (id 3) → **✔** |
| 6 | Orders with invalid customer ref | Orphan detection (FK normally prevents) | 0 rows → **✔** |
| 7 | Events with invalid customer ref | Orphan detection, anonymous events excluded | 0 rows → **✔** |

## 9. Real-World Application
- **Marketing team** uses the segmentation queries to pick a campaign audience
  (e.g. "VIP Milk Tea Reward" pulls the high-value segment).
- **Support team** uses the data-quality checks to answer "why is my campaign target
  count smaller than expected?" — usually missing email/phone or duplicate profiles.
- **Data team** uses duplicate-phone and missing-field checks to clean and dedupe
  customer records before campaigns run.
- **Engineering/Integration team** uses the orphan-reference and anonymous-event
  checks to validate that POS / Website / App data is landing correctly and that
  pre-login tracking still fires.

## 10. Problems Solved
- **Separated customer data**: joins unify customers ↔ orders ↔ events into one view.
- **Unclear customer segments**: concrete, rule-based audiences (VIP, inactive,
  abandoner, birthday, new).
- **Campaign targeting problems**: each segment maps directly to a seeded campaign.
- **Data quality issues**: missing contacts and duplicate phones are surfaced for
  cleanup before they corrupt a campaign send.
- **Anonymous event tracking**: proves behavioral data is captured before login and
  is correctly distinguished from broken/orphan references.

## 11. What Was Not Implemented
- No backend API.
- No production CDP integration.
- No real campaign sending (campaigns are `Draft` simulations only).
- No authentication.
- No frontend.
- No backend Python, SQLAlchemy models, or Alembic migrations were touched.
- This is a learning/portfolio project — **not** production-ready.

## 12. Interview Talking Points
1. "I designed rule-based audience segments (RFM-style: high-value, inactive, new) and
   proved each one returns the right customer against seeded test data."
2. "Cart-abandoner detection uses a **per-customer** EXISTS/NOT EXISTS anti-join — a
   common mistake is checking purchases globally, which silently breaks the segment."
3. "I treat data quality as a support skill: missing email/phone and duplicate-phone
   checks explain most 'my audience count is wrong' tickets."
4. "Duplicate phone is really an **identity-resolution / golden-record** problem — the
   core thing a CDP exists to solve."
5. "I found and reported a real blocker: `schema.sql` failed to run because of a
   `customers_id` vs `customer_id` foreign-key mismatch — I verified the fix end-to-end
   before claiming the queries work."

## 13. Next Recommended Phase
**PHASE 2 — README + Final Report + CV + Interview Pack** (package the project so it is
apply-ready), plus the one-time `schema.sql` / `seed.sql` naming fix from Section 5.

## 14. Current State Classification
**PHASE_1C_1D_SQL_QUERIES_VERIFIED**

The 5 segmentation queries and 7 data-quality checks were executed against correctly
seeded data and all returned the expected key customers. One caveat is flagged
prominently: the repo `sql/schema.sql` must apply the Section 5 naming fix before a
user can run the full pipeline directly from the repo files.
