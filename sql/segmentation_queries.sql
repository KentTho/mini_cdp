-- ============================================================
-- MINI CDP — AUDIENCE SEGMENTATION QUERIES (PostgreSQL)
-- ============================================================
-- Purpose : Turn raw customer / order / event data into reusable
--           marketing audiences (segments) for campaign targeting.
-- Scope   : Read-only SELECT queries. No data is modified.
--
-- SCHEMA NOTE
-- These queries use the canonical singular foreign key `customer_id`
-- on both `orders` and `events`, matching schema.sql, seed.sql, and
-- docs/02_DATABASE_DESIGN.md. (An earlier plural-vs-singular FK naming
-- bug in schema.sql was fixed in Phase 3A.)
-- ============================================================


-- ------------------------------------------------------------
-- QUERY 1 — HIGH-VALUE CUSTOMERS
-- ------------------------------------------------------------
-- Business purpose : Find VIP customers (lifetime spend > 5,000,000 VND)
--                    so marketing can target them with loyalty / reward
--                    campaigns (e.g. "VIP Milk Tea Reward").
-- SQL concepts used: INNER JOIN, GROUP BY, SUM (aggregation), HAVING
--                    (filter on aggregate), ORDER BY.
-- Expected result  : 1 row -> Nguyen Minh Anh (id 1), total = 6,400,000 VND.
-- ------------------------------------------------------------
SELECT
    c.id,
    c.full_name,
    c.email,
    c.phone,
    SUM(o.total_amount) AS total_spending
FROM customers c
JOIN orders o ON o.customer_id = c.id
GROUP BY c.id, c.full_name, c.email, c.phone
HAVING SUM(o.total_amount) > 5000000
ORDER BY total_spending DESC;


-- ------------------------------------------------------------
-- QUERY 2 — INACTIVE CUSTOMERS
-- ------------------------------------------------------------
-- Business purpose : Find customers who have NOT ordered in the last
--                    60 days (or never ordered) so they can be put into
--                    a win-back campaign.
-- SQL concepts used: LEFT JOIN (keep customers with no orders),
--                    MAX(order_date), GROUP BY, HAVING, INTERVAL,
--                    NULL handling, CURRENT_DATE.
-- Logic            : last_order_date IS NULL  -> never ordered
--                    OR last_order_date < now - 60 days -> gone quiet.
-- Expected result  : Tran Van Binh (id 2, last order ~100 days ago) and
--                    Le Hoang Nam (id 3, no orders at all) appear.
-- ------------------------------------------------------------
SELECT
    c.id,
    c.full_name,
    c.email,
    c.phone,
    MAX(o.order_date) AS last_order_date
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
GROUP BY c.id, c.full_name, c.email, c.phone
HAVING MAX(o.order_date) IS NULL
    OR MAX(o.order_date) < CURRENT_DATE - INTERVAL '60 days'
ORDER BY last_order_date ASC NULLS FIRST;


-- ------------------------------------------------------------
-- QUERY 3 — CART ABANDONERS
-- ------------------------------------------------------------
-- Business purpose : Find customers who added a product to cart but
--                    never completed a purchase -> trigger a "complete
--                    your order" reminder (Cart Reminder Campaign).
-- SQL concepts used: EXISTS (has add_to_cart), NOT EXISTS (no purchase),
--                    correlated subqueries.
-- IMPORTANT        : The NOT EXISTS check is correlated PER customer
--                    (e2.customer_id = c.id). It must NOT be a global
--                    "does any purchase exist" check, otherwise no one
--                    would ever qualify.
-- Note             : "purchase" is checked in BOTH the events table
--                    (behavioral) and orders table (transactional) so a
--                    customer who bought via POS without a purchase event
--                    is not wrongly flagged.
-- Expected result  : Le Hoang Nam (id 3) — has add_to_cart, no purchase
--                    event, and 0 orders.
-- ------------------------------------------------------------
SELECT
    c.id,
    c.full_name,
    c.email,
    c.phone
FROM customers c
WHERE EXISTS (
        SELECT 1 FROM events e
        WHERE e.customer_id = c.id
          AND e.event_name = 'add_to_cart'
    )
  AND NOT EXISTS (
        SELECT 1 FROM events e2
        WHERE e2.customer_id = c.id
          AND e2.event_name = 'purchase'
    )
  AND NOT EXISTS (
        SELECT 1 FROM orders o
        WHERE o.customer_id = c.id
    )
ORDER BY c.id;


-- ------------------------------------------------------------
-- QUERY 4 — BIRTHDAY-MONTH CUSTOMERS
-- ------------------------------------------------------------
-- Business purpose : Find customers celebrating a birthday THIS month so
--                    marketing can send a birthday voucher.
-- SQL concepts used: EXTRACT(MONTH FROM ...), CURRENT_DATE, WHERE.
-- IMPORTANT NOTE   : The result is date-dependent. The seed gives
--                    Vo Thanh Lam (id 5) a FIXED birthday in MAY (month 5).
--                    He appears ONLY when the query is run during May.
--                    Run in June (current) -> 0 rows, which is correct.
--                    To demo the logic regardless of month, see the
--                    commented "demo" query below.
-- Expected result  : In May -> Vo Thanh Lam. Other months -> 0 rows.
-- ------------------------------------------------------------
SELECT
    c.id,
    c.full_name,
    c.email,
    c.phone,
    c.birthday
FROM customers c
WHERE c.birthday IS NOT NULL
  AND EXTRACT(MONTH FROM c.birthday) = EXTRACT(MONTH FROM CURRENT_DATE)
ORDER BY c.id;

-- DEMO (month-independent) — uncomment to prove the logic works any day:
-- SELECT c.id, c.full_name, c.birthday
-- FROM customers c
-- WHERE EXTRACT(MONTH FROM c.birthday) = 5;   -- forces May -> Vo Thanh Lam


-- ------------------------------------------------------------
-- QUERY 5 — NEW CUSTOMERS
-- ------------------------------------------------------------
-- Business purpose : Find customers who registered in the last 30 days so
--                    they can receive a welcome / onboarding campaign.
-- SQL concepts used: created_at, CURRENT_DATE, INTERVAL, WHERE.
-- Note             : Customers seeded at exactly NOW() - 30 days sit on
--                    the boundary; whether they appear depends on the
--                    exact run time. Customer 4 (10 days) is safely inside.
-- Expected result  : Pham Gia Han (id 4) appears. Nguyen An Nhien (id 10,
--                    ~30 days) is borderline and may or may not appear.
-- ------------------------------------------------------------
SELECT
    c.id,
    c.full_name,
    c.email,
    c.phone,
    c.created_at
FROM customers c
WHERE c.created_at >= CURRENT_DATE - INTERVAL '30 days'
ORDER BY c.created_at DESC;
