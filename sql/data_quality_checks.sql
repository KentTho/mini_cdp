-- ============================================================
-- MINI CDP — DATA QUALITY CHECKS (PostgreSQL)
-- ============================================================
-- Purpose : Diagnostic SQL a CDP support / implementation engineer runs
--           to explain "why is my campaign audience wrong?" and to catch
--           bad data coming from POS / Website / App integrations.
-- Scope   : Read-only SELECT queries. No data is modified.
--
-- SCHEMA ASSUMPTION
-- Uses the canonical singular foreign key `customer_id` on `orders` and
-- `events` (see header note in segmentation_queries.sql and the report).
-- ============================================================


-- ------------------------------------------------------------
-- CHECK 1 — MISSING EMAIL
-- ------------------------------------------------------------
-- Why it matters : Email campaigns silently skip these profiles. A
--                  shrinking "reachable by email" count is a classic
--                  support ticket. Catches both NULL and '' (empty string).
-- SQL concepts   : WHERE, IS NULL, TRIM, OR.
-- Expected result: Dang Minh Chau (id 6).
-- ------------------------------------------------------------
SELECT id, full_name, phone, email
FROM customers
WHERE email IS NULL OR TRIM(email) = ''
ORDER BY id;


-- ------------------------------------------------------------
-- CHECK 2 — MISSING PHONE
-- ------------------------------------------------------------
-- Why it matters : SMS / Zalo campaigns cannot reach a profile with no
--                  phone. Same "audience smaller than expected" symptom.
-- SQL concepts   : WHERE, IS NULL, TRIM, OR.
-- Expected result: Bui Quoc Huy (id 7).
-- ------------------------------------------------------------
SELECT id, full_name, phone, email
FROM customers
WHERE phone IS NULL OR TRIM(phone) = ''
ORDER BY id;


-- ------------------------------------------------------------
-- CHECK 3 — DUPLICATE PHONE (identity resolution)
-- ------------------------------------------------------------
-- Why it matters : Two profiles sharing one phone usually means the same
--                  real person was created twice -> double-messaging,
--                  wrong spend totals, broken identity resolution. This is
--                  the core "golden record" problem a CDP must solve.
-- SQL concepts   : GROUP BY, HAVING COUNT(*) > 1, aggregation.
-- Expected result: phone 0901999999 with profile_count = 2.
-- ------------------------------------------------------------
-- 3a) Summary: which phone numbers are duplicated, and how many times.
SELECT phone, COUNT(*) AS profile_count
FROM customers
WHERE phone IS NOT NULL AND TRIM(phone) <> ''
GROUP BY phone
HAVING COUNT(*) > 1
ORDER BY profile_count DESC;

-- 3b) Detail: the actual duplicate profiles, for the support agent to merge.
-- Expected: Hoang Bao Ngoc (id 8) and Phan Duc Khang (id 9).
SELECT id, full_name, phone, email, city
FROM customers
WHERE phone IN (
    SELECT phone
    FROM customers
    WHERE phone IS NOT NULL AND TRIM(phone) <> ''
    GROUP BY phone
    HAVING COUNT(*) > 1
)
ORDER BY phone, id;


-- ------------------------------------------------------------
-- CHECK 4 — ANONYMOUS EVENTS (pre-login tracking)
-- ------------------------------------------------------------
-- Why it matters : Proves the website/app is tracking visitors BEFORE
--                  they log in (customer_id NULL, anonymous_id present).
--                  These events get stitched to a real customer once the
--                  visitor logs in. A sudden drop to 0 means the front-end
--                  tracking SDK broke — a real support signal.
-- SQL concepts   : WHERE, IS NULL / IS NOT NULL.
-- Expected result: 12 anonymous events across anon_001..anon_006.
-- ------------------------------------------------------------
SELECT id, anonymous_id, event_name, event_source, page_url, event_time
FROM events
WHERE customer_id IS NULL
  AND anonymous_id IS NOT NULL
ORDER BY event_time DESC;


-- ------------------------------------------------------------
-- CHECK 5 — CUSTOMERS WITHOUT ORDERS
-- ------------------------------------------------------------
-- Why it matters : Registered but never purchased = prime target for an
--                  activation / first-order-discount campaign. Also a data
--                  validation check (did order import actually land?).
-- SQL concepts   : LEFT JOIN anti-join (o.id IS NULL keeps unmatched rows).
-- Expected result: Le Hoang Nam (id 3) — registered, 0 orders.
-- ------------------------------------------------------------
SELECT c.id, c.full_name, c.email, c.phone
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
WHERE o.id IS NULL
ORDER BY c.id;


-- ------------------------------------------------------------
-- CHECK 6 — ORDERS WITH INVALID CUSTOMER REFERENCE
-- ------------------------------------------------------------
-- Why it matters : An order pointing to a non-existent customer is an
--                  orphan record. Foreign keys normally PREVENT this, so
--                  this should return 0 rows — but it is still valuable
--                  support diagnostic SQL for systems where FKs are
--                  disabled, or for staging tables loaded before validation.
-- SQL concepts   : LEFT JOIN anti-join, IS NOT NULL guard.
-- Expected result: 0 rows (FK enforced).
-- ------------------------------------------------------------
SELECT o.id AS order_id, o.order_code, o.customer_id
FROM orders o
LEFT JOIN customers c ON c.id = o.customer_id
WHERE o.customer_id IS NOT NULL
  AND c.id IS NULL
ORDER BY o.id;


-- ------------------------------------------------------------
-- CHECK 7 — EVENTS WITH INVALID CUSTOMER REFERENCE
-- ------------------------------------------------------------
-- Why it matters : An event whose customer_id points to a deleted/missing
--                  customer is broken behavioral data. Anonymous events
--                  (customer_id IS NULL) are LEGITIMATE and must NOT be
--                  counted as invalid — hence the IS NOT NULL guard.
-- SQL concepts   : LEFT JOIN anti-join, IS NOT NULL guard.
-- Expected result: 0 rows (anonymous events correctly excluded).
-- ------------------------------------------------------------
SELECT e.id AS event_id, e.event_name, e.customer_id
FROM events e
LEFT JOIN customers c ON c.id = e.customer_id
WHERE e.customer_id IS NOT NULL
  AND c.id IS NULL
ORDER BY e.id;
