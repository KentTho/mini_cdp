-- PHASE 1A TODO:
-- You must write CREATE TABLE statements for 5 PostgreSQL tables:
-- 1. customers (id, full_name, phone, email, gender, birthday, city, created_at, updated_at)
--    - id should be primary key.
--    - full_name should be required.
--    - phone/email may be missing because real CDP data can be incomplete.
--    - phone should NOT be unique in Phase 1 so duplicate phone can be used for data quality practice.
--    - created_at should have a default timestamp.
--    - updated_at should have a default timestamp.
--
-- 2. orders (id, customer_id, order_code, total_amount, channel, store_name, order_date, created_at)
--    - customer_id should reference customers(id).
--    - order_code should be unique.
--    - total_amount should be greater than 0.
--    - channel should allow only POS, Website, App.
--    - order_date is required.
--
-- 3. events (id, customer_id, anonymous_id, event_name, event_source, page_url, product_name, event_time, created_at)
--    - customer_id can be NULL because anonymous website users may not be logged in.
--    - anonymous_id can store anonymous visitor tracking id.
--    - event_name should allow only page_view, product_view, add_to_cart, purchase, login, click_voucher.
--    - event_source should allow only Website, App.
--    - event_time is required.
--
-- 4. segments (id, segment_name, description, rule_type, created_at)
--
-- 5. campaigns (id, campaign_name, channel, segment_name, message, status, created_at)
--    - channel should allow Email, SMS, Zalo, Push.
--    - status should allow Draft, Scheduled, Sent, Cancelled.

-- ============================================================
-- LOCAL DEVELOPMENT RESET ONLY
-- Use this only for local learning/practice.
-- Do NOT use destructive DROP statements in production.
-- ============================================================

-- Write your SQL below:
DROP TABLE IF EXISTS campaigns CASCADE;
DROP TABLE IF EXISTS segments CASCADE;
DROP TABLE IF EXISTS events CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS customers CASCADE;

CREATE TABLE customers(
    id          SERIAL PRIMARY KEY,
    full_name   VARCHAR(100)      NOT NULL,
    phone       VARCHAR(20),
    email       VARCHAR(100),
    gender      VARCHAR(10),
    birthday    DATE,
    city        VARCHAR(50),
    created_at  TIMESTAMP        DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP        DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE orders(
    id              SERIAL primary key,
    customer_id     int not null references customers(id),
    order_code      varchar(50) unique not null,
    total_amount    NUMERIC(12,2) not null CHECK (total_amount > 0),
    channel         varchar(20) not null CHECK (channel in ('POS', 'Website', 'App')),
    store_name      varchar(100),
    order_date      TIMESTAMP not null,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    unique(order_code)
);

CREATE TABLE events(
    id                  SERIAL primary key,
    customer_id         int references customers(id),
    anonymous_id        varchar(100),
    event_name          varchar(50) not null CHECK(
        event_name IN ('page_view', 'product_view', 'add_to_cart', 'purchase', 'login', 'click_voucher')
    ),
    event_source        varchar(20) not null CHECK(
        event_source IN ('Website', 'App')
    ),
    page_url            text,   
    product_name        varchar(200),
    event_time          timestamp not null,
    created_at          timestamp DEFAULT current_timestamp
);

CREATE TABLE segments(
    id              SERIAL PRIMARY KEY,
    segment_name    VARCHAR(50) NOT NULL,
    description     text,
    rule_type       varchar(100)
);

CREATE TABLE campaigns(
    id                  SERIAL primary key,
    campaign_name       varchar(150) not null,
    channel             varchar(20) not null CHECK(
        channel IN ('Email', 'SMS', 'Zalo', 'Push')
    ),
    segment_name        varchar(100) not null,
    message             text,
    status              varchar(20) DEFAULT 'Draft' CHECK(
        status IN ('Draft', 'Scheduled', 'Sent', 'Cancelled')
    )
);