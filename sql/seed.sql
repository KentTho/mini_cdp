-- ============================================================
-- RETAIL/F&B MINI CDP SAMPLE DATA SEED SCRIPT
-- PostgreSQL Compatible
-- ============================================================

-- Clean existing data and reset auto-increment sequences
TRUNCATE TABLE campaigns, segments, events, orders, customers RESTART IDENTITY CASCADE;

-- ============================================================
-- 1. SEEDING CUSTOMERS (10 Profiles with Specific CDP Test Cases)
-- ============================================================
INSERT INTO customers (full_name, phone, email, gender, birthday, city, created_at) VALUES
    -- Customer 1: High-value customer (Spending > 5,000,000 VND)
    ('Nguyen Minh Anh', '0901000001', 'minhanh@example.com', 'Female', '1998-05-20', 'Ho Chi Minh', NOW() - INTERVAL '120 days'),
    
    -- Customer 2: Inactive customer (No orders in the last 60 days)
    ('Tran Van Binh', '0901000002', 'binh@example.com', 'Male', '1995-08-10', 'Ho Chi Minh', NOW() - INTERVAL '180 days'),
    
    -- Customer 3: Cart abandoner (Has add_to_cart event, but 0 purchase events and 0 orders)
    ('Le Hoang Nam', '0901000003', 'nam@example.com', 'Male', '2000-03-15', 'Da Nang', NOW() - INTERVAL '90 days'),
    
    -- Customer 4: New customer (Account created within the last 30 days)
    ('Pham Gia Han', '0901000004', 'han@example.com', 'Female', '2002-11-08', 'Ho Chi Minh', NOW() - INTERVAL '10 days'),
    
    -- Customer 5: Birthday-month customer (Birthday month matches CURRENT_MONTH, i.e., May)
    ('Vo Thanh Lam', '0901000005', 'lam@example.com', 'Male', '1999-05-12', 'Can Tho', NOW() - INTERVAL '200 days'),
    
    -- Customer 6: Data Quality Case - Missing email (Ingestion anomaly)
    ('Dang Minh Chau', '0901000006', NULL, 'Female', '1997-07-21', 'Ho Chi Minh', NOW() - INTERVAL '60 days'),
    
    -- Customer 7: Data Quality Case - Missing phone (Ingestion anomaly)
    ('Bui Quoc Huy', NULL, 'huy@example.com', 'Male', '1996-09-30', 'Ha Noi', NOW() - INTERVAL '70 days'),
    
    -- Customer 8: Data Quality Case - Duplicate phone number 1 (Identity resolution test)
    ('Hoang Bao Ngoc', '0901999999', 'ngoc@example.com', 'Female', '2001-01-18', 'Ho Chi Minh', NOW() - INTERVAL '45 days'),
    
    -- Customer 9: Data Quality Case - Duplicate phone number 2 (Identity resolution test)
    ('Phan Duc Khang', '0901999999', 'khang@example.com', 'Male', '1994-02-25', 'Da Nang', NOW() - INTERVAL '50 days'),
    
    -- Customer 10: Normal baseline customer (Regular purchases and events)
    ('Nguyen An Nhien', '0901000010', 'nhien@example.com', 'Female', '1998-12-02', 'Ho Chi Minh', NOW() - INTERVAL '30 days');

-- ============================================================
-- 2. SEEDING ORDERS (20 Transactions)
-- Uses the canonical singular foreign key `customer_id`.
-- ============================================================
INSERT INTO orders (customer_id, order_code, total_amount, channel, store_name, order_date) VALUES
    -- Customer 1: Total spending is 6,400,000 VND (> 5,000,000 VND limit)
    (1, 'ORD001', 1500000.00, 'POS', 'District 1 Store', NOW() - INTERVAL '90 days'),
    (1, 'ORD002', 1800000.00, 'App', 'Online App', NOW() - INTERVAL '60 days'),
    (1, 'ORD003', 2200000.00, 'Website', 'Website Store', NOW() - INTERVAL '20 days'),
    (1, 'ORD013', 900000.00, 'POS', 'District 1 Store', NOW() - INTERVAL '8 days'),

    -- Customer 2: Only old orders (All transactions > 60 days ago)
    (2, 'ORD004', 120000.00, 'POS', 'District 3 Store', NOW() - INTERVAL '120 days'),
    (2, 'ORD005', 180000.00, 'POS', 'District 3 Store', NOW() - INTERVAL '100 days'),

    -- Customer 3: 0 orders (Abandoned cart user)

    -- Customer 4: New customer orders
    (4, 'ORD006', 95000.00, 'App', 'Online App', NOW() - INTERVAL '5 days'),
    (4, 'ORD020', 180000.00, 'App', 'Online App', NOW() - INTERVAL '2 days'),

    -- Customer 5: Birthday-month customer orders
    (5, 'ORD007', 250000.00, 'Website', 'Website Store', NOW() - INTERVAL '15 days'),
    (5, 'ORD014', 125000.00, 'App', 'Online App', NOW() - INTERVAL '50 days'),

    -- Customer 6: Missing email customer orders
    (6, 'ORD008', 300000.00, 'POS', 'District 7 Store', NOW() - INTERVAL '25 days'),
    (6, 'ORD015', 175000.00, 'Website', 'Website Store', NOW() - INTERVAL '22 days'),

    -- Customer 7: Missing phone customer orders
    (7, 'ORD009', 85000.00, 'App', 'Online App', NOW() - INTERVAL '35 days'),
    (7, 'ORD016', 220000.00, 'POS', 'District 10 Store', NOW() - INTERVAL '70 days'),

    -- Customer 8: Duplicate phone 1 orders
    (8, 'ORD010', 450000.00, 'POS', 'District 1 Store', NOW() - INTERVAL '40 days'),
    (8, 'ORD017', 135000.00, 'App', 'Online App', NOW() - INTERVAL '18 days'),

    -- Customer 9: Duplicate phone 2 orders
    (9, 'ORD011', 550000.00, 'Website', 'Website Store', NOW() - INTERVAL '12 days'),
    (9, 'ORD018', 99000.00, 'POS', 'District 2 Store', NOW() - INTERVAL '7 days'),

    -- Customer 10: Normal baseline customer orders
    (10, 'ORD012', 150000.00, 'POS', 'District 5 Store', NOW() - INTERVAL '10 days'),
    (10, 'ORD019', 210000.00, 'Website', 'Website Store', NOW() - INTERVAL '3 days');

-- ============================================================
-- 3. SEEDING EVENTS (41 Behavioral Logs)
-- Uses the canonical singular foreign key `customer_id`.
-- ============================================================
INSERT INTO events (customer_id, anonymous_id, event_name, event_source, page_url, product_name, event_time) VALUES
    -- Customer 1
    (1, NULL, 'login', 'App', '/login', NULL, NOW() - INTERVAL '20 days'),
    (1, NULL, 'product_view', 'App', '/products/matcha-latte', 'Matcha Latte', NOW() - INTERVAL '19 days'),
    (1, NULL, 'purchase', 'App', '/checkout/success', 'Matcha Latte', NOW() - INTERVAL '19 days'),

    -- Customer 2
    (2, NULL, 'login', 'Website', '/login', NULL, NOW() - INTERVAL '100 days'),
    (2, NULL, 'product_view', 'Website', '/products/black-coffee', 'Black Coffee', NOW() - INTERVAL '100 days'),

    -- Customer 3: Cart abandoner (Add to cart, but no orders and no purchase events)
    (3, NULL, 'login', 'Website', '/login', NULL, NOW() - INTERVAL '3 days'),
    (3, NULL, 'page_view', 'Website', '/', NULL, NOW() - INTERVAL '3 days'),
    (3, NULL, 'product_view', 'Website', '/products/brown-sugar-milk-tea', 'Brown Sugar Milk Tea', NOW() - INTERVAL '3 days'),
    (3, NULL, 'add_to_cart', 'Website', '/cart', 'Brown Sugar Milk Tea', NOW() - INTERVAL '3 days'),

    -- Customer 4
    (4, NULL, 'login', 'App', '/login', NULL, NOW() - INTERVAL '5 days'),
    (4, NULL, 'product_view', 'App', '/products/peach-tea', 'Peach Tea', NOW() - INTERVAL '5 days'),
    (4, NULL, 'purchase', 'App', '/checkout/success', 'Peach Tea', NOW() - INTERVAL '5 days'),

    -- Customer 5
    (5, NULL, 'click_voucher', 'App', '/voucher', NULL, NOW() - INTERVAL '10 days'),
    (5, NULL, 'product_view', 'Website', '/products/soy-milk', 'Soy Milk', NOW() - INTERVAL '10 days'),

    -- Customer 6
    (6, NULL, 'page_view', 'Website', '/', NULL, NOW() - INTERVAL '8 days'),
    (6, NULL, 'product_view', 'Website', '/products/latte', 'Latte', NOW() - INTERVAL '8 days'),
    (6, NULL, 'purchase', 'Website', '/checkout/success', 'Latte', NOW() - INTERVAL '8 days'),

    -- Customer 7
    (7, NULL, 'page_view', 'App', '/', NULL, NOW() - INTERVAL '12 days'),
    (7, NULL, 'product_view', 'App', '/products/milk-tea', 'Milk Tea', NOW() - INTERVAL '12 days'),

    -- Customer 8
    (8, NULL, 'login', 'Website', '/login', NULL, NOW() - INTERVAL '15 days'),
    (8, NULL, 'product_view', 'Website', '/products/cappuccino', 'Cappuccino', NOW() - INTERVAL '15 days'),
    (8, NULL, 'purchase', 'Website', '/checkout/success', 'Cappuccino', NOW() - INTERVAL '15 days'),

    -- Customer 9
    (9, NULL, 'login', 'App', '/login', NULL, NOW() - INTERVAL '6 days'),
    (9, NULL, 'product_view', 'App', '/products/americano', 'Americano', NOW() - INTERVAL '6 days'),
    (9, NULL, 'purchase', 'App', '/checkout/success', 'Americano', NOW() - INTERVAL '6 days'),

    -- Customer 10
    (10, NULL, 'login', 'Website', '/login', NULL, NOW() - INTERVAL '4 days'),
    (10, NULL, 'product_view', 'Website', '/products/oolong-tea', 'Oolong Tea', NOW() - INTERVAL '4 days'),
    (10, NULL, 'add_to_cart', 'Website', '/cart', 'Oolong Tea', NOW() - INTERVAL '4 days'),
    (10, NULL, 'purchase', 'Website', '/checkout/success', 'Oolong Tea', NOW() - INTERVAL '4 days'),

    -- Anonymous events (No customer relation yet, anonymous visitor tracking)
    (NULL, 'anon_001', 'page_view', 'Website', '/', NULL, NOW() - INTERVAL '1 day'),
    (NULL, 'anon_001', 'product_view', 'Website', '/products/matcha-latte', 'Matcha Latte', NOW() - INTERVAL '1 day'),
    (NULL, 'anon_002', 'page_view', 'Website', '/', NULL, NOW() - INTERVAL '2 days'),
    (NULL, 'anon_002', 'product_view', 'Website', '/products/black-coffee', 'Black Coffee', NOW() - INTERVAL '2 days'),
    (NULL, 'anon_003', 'page_view', 'App', '/', NULL, NOW() - INTERVAL '1 day'),
    (NULL, 'anon_003', 'product_view', 'App', '/products/peach-tea', 'Peach Tea', NOW() - INTERVAL '1 day'),
    (NULL, 'anon_004', 'page_view', 'Website', '/', NULL, NOW() - INTERVAL '5 hours'),
    (NULL, 'anon_004', 'add_to_cart', 'Website', '/cart', 'Soy Milk', NOW() - INTERVAL '5 hours'),
    (NULL, 'anon_005', 'page_view', 'App', '/', NULL, NOW() - INTERVAL '4 hours'),
    (NULL, 'anon_005', 'click_voucher', 'App', '/voucher', NULL, NOW() - INTERVAL '4 hours'),
    (NULL, 'anon_006', 'page_view', 'Website', '/', NULL, NOW() - INTERVAL '3 hours'),
    (NULL, 'anon_006', 'product_view', 'Website', '/products/latte', 'Latte', NOW() - INTERVAL '3 hours');

-- ============================================================
-- 4. SEEDING SEGMENTS (5 CDP Audience Definitions)
-- ============================================================
INSERT INTO segments (segment_name, description, rule_type) VALUES
    ('High-value customers', 'Customers with total spending greater than 5,000,000 VND', 'spending_based'),
    ('Inactive customers', 'Customers with no orders in the last 60 days or no orders at all', 'time_based'),
    ('Cart abandoners', 'Customers who added products to cart but did not purchase', 'event_based'),
    ('Birthday-month customers', 'Customers whose birthday month is the current month', 'profile_based'),
    ('New customers', 'Customers created within the last 30 days', 'time_based');

-- ============================================================
-- 5. SEEDING CAMPAIGNS (3 Automated Campaign Simulations)
-- ============================================================
INSERT INTO campaigns (campaign_name, channel, segment_name, message, status) VALUES
    ('VIP Milk Tea Reward', 'Email', 'High-value customers', 'Thank you for being our VIP customer. Enjoy a special reward this week.', 'Draft'),
    ('Win-back Inactive Customers', 'Zalo', 'Inactive customers', 'We miss you. Come back and get 20% off your next drink.', 'Draft'),
    ('Cart Reminder Campaign', 'Push', 'Cart abandoners', 'You still have items in your cart. Complete your order today.', 'Draft');