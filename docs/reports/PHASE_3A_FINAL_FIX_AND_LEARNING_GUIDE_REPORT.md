# PHASE 3A FINAL FIX AND LEARNING GUIDE REPORT

_Date: 2026-06-05_

## 1. Goal
Apply the final critical fix so the project runs out-of-the-box, and create a Vietnamese
learning guide so the student fully understands the project before applying.

Targets:
1. `schema.sql` uses `customer_id` consistently.
2. `seed.sql` uses `customer_id` consistently.
3. `schema.sql`, `seed.sql`, `segmentation_queries.sql`, `data_quality_checks.sql` all run
   directly.
4. Create `docs/PROJECT_LEARNING_GUIDE_VI.md`.
5. Create this report.
6. No backend APIs added; no production-readiness overclaim.

## 2. Safety Check
- **Current directory**: `E:\Java_Backend\Antomi\mini-cdp-retail-fnb`
- **Git**: Not a git repository (`fatal: not a git repository`). Continued because all files
  are inside the project folder. No `git add/commit/push/reset/restore/stash` was run.

## 3. Files Inspected
- `sql/schema.sql`, `sql/seed.sql`, `sql/segmentation_queries.sql`, `sql/data_quality_checks.sql`
- `docs/CV_PROJECT_BULLETS.md`
- `docs/reports/FINAL_QUALITY_GATE_REVIEW.md`
- `docs/reports/PHASE_1C_1D_SQL_QUERIES_REPORT.md`
- (existence confirmed) `README.md`, `docs/FINAL_PROJECT_REPORT.md`, `docs/07_INTERVIEW_NOTES.md`

No backend Python business files were inspected or modified.

## 4. Critical Fixes Applied
These are exactly the minimal fixes prescribed in `FINAL_QUALITY_GATE_REVIEW.md` §9.

**`sql/schema.sql`**
- `orders` table: column `customers_id` → `customer_id` (kept inline
  `int not null references customers(id)`).
- `orders` table: **removed** the broken duplicate FK line
  `foreign key (customer_id) references customers(id),` (was referencing a column that did
  not exist, causing the crash).
- `events` table: column `customers_id` → `customer_id` (kept inline `int references customers(id)`).
- `events` table: **removed** the duplicate FK line `foreign key (customers_id) references customers(id)`.

**`sql/seed.sql`**
- `events` insert column list: `customers_id` → `customer_id`.
- Updated two misleading comment notes that referenced the old `customers_id` workaround.

**`sql/segmentation_queries.sql`**
- Updated the header note (the schema bug is now fixed, not pending).

**Result of the canonical-name sweep:** a repo-wide search of `sql/` for `customers_id`
returns **0 matches**. `customer_id` is the single canonical name everywhere.

## 5. Verification Result (ACTUALLY RUN)
Environment: PostgreSQL 17.6, `localhost:5432`, db `mini_cdp_db`, user `admin`.
All four repo files were run **unedited, directly from disk**.

| Step | Command | Result |
|------|---------|--------|
| Schema | `psql ... -f sql/schema.sql` | exit 0 — 5 tables created, **no error** |
| Seed | `psql ... -f sql/seed.sql` | exit 0 — `INSERT 0 10/20/41/5/3`, **no error** |
| Segmentation | `psql ... -f sql/segmentation_queries.sql` | exit 0 — 0 error lines |
| Data quality | `psql ... -f sql/data_quality_checks.sql` | exit 0 — 0 error lines |

Row counts (exact match to expected):

| table     | count | expected |
|-----------|-------|----------|
| customers | 10    | 10       |
| orders    | 20    | 20       |
| events    | 41    | 41       |
| segments  | 5     | 5        |
| campaigns | 3     | 3        |

Key result spot-checks (all matched):
- High-value → Nguyen Minh Anh, 6,400,000.00
- Inactive → Tran Van Binh + Le Hoang Nam
- Cart abandoner / no-orders → Le Hoang Nam
- New customer → Pham Gia Han
- Missing email → Dang Minh Chau (6); Missing phone → Bui Quoc Huy (7)
- Duplicate phone → 0901999999 ×2 → Hoang Bao Ngoc (8) + Phan Duc Khang (9)
- Anonymous events → 12 rows (anon_001..006)
- Orphan order/event references → 0 rows (FK enforced; anonymous events excluded)

Reproduce locally:
```bash
psql -h localhost -p 5432 -U admin -d mini_cdp_db -f sql/schema.sql
psql -h localhost -p 5432 -U admin -d mini_cdp_db -f sql/seed.sql
psql -h localhost -p 5432 -U admin -d mini_cdp_db -f sql/segmentation_queries.sql
psql -h localhost -p 5432 -U admin -d mini_cdp_db -f sql/data_quality_checks.sql
```
(DB password is in `.env.example`: `123456`.)

## 6. Learning Guide Created
`docs/PROJECT_LEARNING_GUIDE_VI.md` (Vietnamese), 15 sections:
what the project is; the business problem; JD mapping table; data-flow; the 5 tables; the 10
seed personas; the 5 segmentation queries; the 7 data-quality checks; SQL fundamentals table;
CDP/MarTech concepts; a STAR problem-solving story; CV bullets (full + short); 30s/1-min VI +
1-min EN pitches; an honest "do not overclaim" list; and a strong answer to "if AI did it all,
what did you contribute?".

## 7. Project Readiness for CV
**Ready.** The single blocking issue (schema crash) is fixed and verified end-to-end; the full
SQL pipeline now runs directly from the repo. Supporting CV/interview docs already exist
(`CV_PROJECT_BULLETS.md`, `07_INTERVIEW_NOTES.md`, `FINAL_PROJECT_REPORT.md`) and the new
Vietnamese guide lets the student explain the whole project confidently.

## 8. Remaining Limitations
- No backend API (only project structure / placeholders).
- No production CDP integration.
- No real campaign sending (campaigns are static `Draft` rows).
- No frontend.
- Local PostgreSQL only — not deployed.

## 9. Next Recommended Step
Use `docs/CV_PROJECT_BULLETS.md` (and the Vietnamese guide §12–13) to update the CV and apply.
Optional post-apply improvements: implement FastAPI `POST /events` and `/orders` ingestion
routes and a Postman collection.

## 10. Current State Classification
**PROJECT_READY_FOR_CV_AFTER_FINAL_FIX**
The critical fix is applied AND verified by actually running all four SQL files against a live
PostgreSQL instance with correct counts and expected results.
