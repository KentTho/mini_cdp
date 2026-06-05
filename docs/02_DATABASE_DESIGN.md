# DATABASE DESIGN

## Purpose
This document defines the PostgreSQL schema practice tasks for the Mini CDP project.

## Practice Requirements

You must design 5 PostgreSQL tables with the following requirements:

### 1. customers
Required columns:
- id
- full_name
- phone
- email
- gender
- birthday
- city
- created_at
- updated_at

Rules you must consider:
- `id` should be primary key.
- `full_name` should be required.
- `phone`/`email` may be missing because real CDP data can be incomplete.
- `phone` should NOT be unique in Phase 1 so duplicate phone can be used for data quality practice.
- `created_at` should have a default timestamp.
- `updated_at` should have a default timestamp.

### 2. orders
Required columns:
- id
- customer_id
- order_code
- total_amount
- channel
- store_name
- order_date
- created_at

Rules you must consider:
- `customer_id` should reference `customers(id)`.
- `order_code` should be unique.
- `total_amount` should be greater than 0.
- `channel` should allow only POS, Website, App.
- `order_date` is required.

### 3. events
Required columns:
- id
- customer_id
- anonymous_id
- event_name
- event_source
- page_url
- product_name
- event_time
- created_at

Rules you must consider:
- `customer_id` can be NULL because anonymous website users may not be logged in.
- `anonymous_id` can store anonymous visitor tracking id.
- `event_name` should allow only page_view, product_view, add_to_cart, purchase, login, click_voucher.
- `event_source` should allow only Website, App.
- `event_time` is required.

### 4. segments
Required columns:
- id
- segment_name
- description
- rule_type
- created_at

Seed examples:
- High-value customers
- Inactive customers
- Cart abandoners
- Birthday-month customers
- New customers

### 5. campaigns
Required columns:
- id
- campaign_name
- channel
- segment_name
- message
- status
- created_at

Rules you must consider:
- `channel` should allow Email, SMS, Zalo, Push.
- `status` should allow Draft, Scheduled, Sent, Cancelled.

## Seed Data Practice Requirements

You must create sample data with purpose.

Minimum for first practice:
- 10 customers
- 20 orders
- 40 events
- 5 segments
- 3 campaigns

The seed data must include:
1. At least 1 high-value customer with total spending > 5,000,000 VND.
2. At least 1 inactive customer with no orders in the last 60 days.
3. At least 1 cart abandoner with add_to_cart but no purchase.
4. At least 1 new customer created within the last 30 days.
5. At least 1 birthday-month customer.
6. At least 1 customer missing email.
7. At least 1 customer missing phone.
8. At least 2 customers sharing the same phone number for duplicate phone check.
