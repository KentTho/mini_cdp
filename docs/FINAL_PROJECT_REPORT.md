# FINAL PROJECT REPORT — Mini CDP for Retail/F&B

## 1. Project Context
This project was developed to serve as a portfolio demonstration for a **Technical Customer Support Executive** or **CDP (Customer Data Platform) Implementation Fresher** role. In these positions, the primary challenge is bridging the gap between non-technical business users (like marketers) and backend data systems. This project simulates a simplified relational database environment (PostgreSQL) to show how customer profile data, purchase transactions, and digital tracking events are managed, consolidated, and queried to solve real-world F&B and retail business issues.

## 2. Business Problem
In the Retail and Food & Beverage (F&B) industry, customer interactions are heavily fragmented:
* **CRM platforms** hold basic contact profiles (e.g., email, mobile number, city).
* **POS systems** record physical, in-store transactions.
* **E-commerce websites** and **mobile apps** capture online purchases and track web/app browsing history.
Because these systems do not natively talk to one another, brands face a massive data silo challenge. Marketers cannot create comprehensive customer segments (e.g., identifying customers who look at drinks online but only buy at physical stores). More importantly, support teams struggle to troubleshoot customer issues: if a user claims they did not receive a "VIP Reward" coupon, a support engineer has to manually check multiple platforms to confirm the user's spending data and contact details.

## 3. Proposed Solution
The solution is a **Mini CDP simulation** that consolidates fragmented data into a unified database structure:
1. **Unification**: Aggregating raw customer profiles, order history, and behavioral events into unified SQL tables.
2. **Identity Stitching & Resolution**: Implementing patterns (like matching phone numbers) to handle duplicate profiles and track pre-login anonymous behavior.
3. **Audience Segmentation**: Creating automated SQL queries that extract clean, targeted customer lists (e.g., high-value VIPs, inactive customers, cart abandoners) to feed marketing campaigns.
4. **Data Quality Audits**: Developing diagnostic scripts to identify missing profile fields, duplication rates, and orphaned reference links, giving support engineers the queries they need to troubleshoot delivery failures.

## 4. System Data Flow
The logical progression of data through the Mini CDP consists of the following steps:

1. **Customer Profile Data Ingestion**: Profile data (name, email, phone, birthday, city) is imported from the CRM system into the `customers` table. Some records may contain missing emails or phone numbers due to manual input errors.
2. **Order Data Ingestion**: Offline transactions from store POS systems and online transactions from the website/mobile app are written to the `orders` table, linked via `customer_id`.
3. **Event Tracking Ingestion**: User actions (views, logins, add-to-carts) are tracked on the website and app, and streamed to the `events` table. If the user is logged out, the event is saved with an `anonymous_id` and a `NULL` `customer_id`. Once the user logs in, their new events are mapped to their `customer_id`.
4. **Audience Segmentation**: SQL scripts process the database to group customers into segments according to specific business rules (e.g., locating VIPs based on order totals).
5. **Campaign Setup**: Specific campaigns (e.g., VIP Email, Zalo Win-back, App Push Notifications) are linked to these generated segments.
6. **Data Quality Check**: Diagnostic scripts analyze the ingestion health of the platform, flagging duplicates or missing emails.
7. **Support Troubleshooting**: When a support ticket is created (e.g., "Why did my Zalo voucher fail to send?"), support runs checks to diagnose if the customer's phone number was missing or if they had duplicate profiles.

## 5. Database Tables and Their Roles
The database utilizes five tables, each playing a specific role in a retail data architecture:
* **`customers` (Identity Layer)**: Acts as the "Golden Record" directory. It stores the primary identifiers (email, phone) that marketing channels use to contact the customer.
* **`orders` (Transactional Layer)**: Stores purchase history. It tracking the monetary value and frequency of customer buys, which is critical for RFM (Recency, Frequency, Monetary) segmentation.
* **`events` (Behavioral Layer)**: Records clickstream actions. By capturing `add_to_cart` and `product_view` events, it allows the business to measure customer intent prior to purchase.
* **`segments` (Targeting Definition Layer)**: Stores metadata for target groups. It categorizes the rules (spending-based, time-based, event-based) that define campaign audiences.
* **`campaigns` (Outbound Activation Layer)**: Simulates the execution of marketing messages. It links specific campaigns to the correct customer segments and tracks their sending channels.

## 6. Business Cases Covered
The seed data and SQL scripts cover nine key real-world business scenarios:
* **High-Value Customer (VIP)**: Identifying customers whose lifetime spending exceeds 5,000,000 VND. In our seed, Customer 1 (`Nguyen Minh Anh`) represents this case with a total spend of 6,400,000 VND across 4 orders.
* **Inactive Customer**: Isolating customers who haven't ordered in the last 60 days (or ever) to trigger a win-back campaign. Customer 2 (`Tran Van Binh`) has only old orders, and Customer 3 (`Le Hoang Nam`) has none, making them the target group.
* **Cart Abandoner**: Spotting customers who added items to their shopping cart but never completed a purchase or order. Customer 3 (`Le Hoang Nam`) added "Brown Sugar Milk Tea" to his cart 3 days ago but has no orders.
* **New Customer**: Welcoming users who registered in the last 30 days. Customer 4 (`Pham Gia Han`), created 10 days ago, is targeted.
* **Birthday-Month Customer**: Targeting customers celebrating a birthday this month to send automated gift vouchers. Customer 5 (`Vo Thanh Lam`) has a birthday in May.
* **Missing Email**: Spotting profiles with NULL emails (Customer 6, `Dang Minh Chau`) to ensure they are excluded from email campaigns, avoiding bounce errors.
* **Missing Phone**: Spotting profiles with NULL phones (Customer 7, `Bui Quoc Huy`) to prevent SMS/Zalo campaign execution failures.
* **Duplicate Phone**: Highlighting data quality anomalies where two customer records share the same mobile number (Customer 8, `Hoang Bao Ngoc` and Customer 9, `Phan Duc Khang` share `'0901999999'`). In a real CDP, this triggers a merge process to resolve identity.
* **Anonymous Events**: Recording page and product views from visitors who are not logged in (`customer_id IS NULL`, `anonymous_id = 'anon_xxx'`), verifying that the web tracking SDK is active.

## 7. SQL Logic Explained
Understanding the SQL structures used in this project is essential for managing platform data:
* **`JOIN` (Inner Join)**: Combines tables when there is a match in both. We use `customers JOIN orders ON orders.customer_id = customers.id` because we only want to calculate spending for customers who have actually made purchases.
* **`LEFT JOIN`**: Retains all rows from the left table (`customers`) even if there are no matching rows in the right table (`orders`). This is crucial for finding *inactive* customers or customers who have never bought anything, as their order fields return as `NULL`.
* **`GROUP BY` & `HAVING`**: `GROUP BY` aggregates transaction lines into summary rows per customer. Because the SQL `WHERE` clause filters individual rows *before* aggregation, we must use `HAVING` to filter groups *after* they are summed (e.g., `HAVING SUM(orders.total_amount) > 5000000`).
* **`EXISTS` & `NOT EXISTS`**: These are used for subqueries to check if a specific condition is met. In the Cart Abandoner query, we check if there `EXISTS` an `add_to_cart` event for a customer, but `NOT EXISTS` a `purchase` event and `NOT EXISTS` a matching order record.
* **`NULL` Checks**: Using `email IS NULL` or `TRIM(email) = ''` filters out empty inputs, which is standard data sanitization for technical support agents checking contact status.
* **Date Intervals**: PostgreSQL's `CURRENT_DATE - INTERVAL '60 days'` performs date arithmetic, allowing the query to dynamically adjust its range regardless of what day it is executed.

## 8. How This Applies to Real Work
As a Technical Customer Support Executive or CDP Implementation specialist, this project simulates core responsibilities:
* **Campaign Setup**: When marketing complains that a target audience size is too small, I can inspect the SQL filters defining the segment.
* **Data Integration Verification**: By running checks for invalid customer references, I can verify if the CRM or POS ETL (Extract, Transform, Load) pipelines are importing data correctly.
* **CDP Support & Troubleshooting**: Running a duplicate phone check allows me to explain why a customer received two duplicate SMS messages or why their loyalty points were split across two separate accounts.
* **Cross-Team Collaboration**: I can write read-only diagnostic SQL queries to retrieve raw tables and present concrete bugs to Product, Data, or Engineering teams (e.g., "The web SDK is sending anonymous events but the `anonymous_id` is missing in 15% of records").

## 9. Problems This Project Solves
* **Audience Identification**: Solves the problem of manually digging through transaction spreadsheets by writing queries that automatically identify VIP, inactive, and cart-abandoned groups.
* **Data Quality Visualization**: Identifies exactly which records have ingestion errors (missing contact points or duplicate profiles) before campaigns run.
* **Identity Resolution Modeling**: Illustrates the challenge of resolving duplicate records (same phone number, different names/emails), showing how CDPs must reconcile records to form a "Golden Profile".
* **Tracking SDK Health Check**: Audits whether the web/app tracking scripts are successfully logging behavioral events or if the system is dropping pre-login event tracking.

## 10. AI-assisted Development Reflection
During the development of this project, I used AI as an implementation assistant and code reviewer:
* **Where AI Helped**: AI was highly effective in generating table structures, proposing realistic seed cases for the 10 customers, and drafting base SQL statements.
* **Where Human Review Was Critical**:
  * **Database Column Naming Mismatch**: The initial generated `schema.sql` contained a critical syntax error where the column was named `customers_id` (plural) but referenced as `customer_id` (singular) in the foreign key constraint. This caused database creation crashes. I identified this mismatch, audited the schema, and documented the required fix.
  * **Dialect Differences**: Corrected SQL-Server specific syntax (like `GETDATE()`) to PostgreSQL-compliant functions (like `NOW()`, `CURRENT_DATE`, and `INTERVAL`).
  * **Business Logic Verification**: Ensured that the Cart Abandoner query checked both the behavioral events table *and* the transactional orders table, preventing customers who bought via physical POS from being incorrectly flagged as cart abandoners.

## 11. Current Limitations
This project is an **educational SQL-based simulation** and has several deliberate boundaries:
* **No Live Backend/API**: The folder structure has placeholders, but no Python/FastAPI code is implemented.
* **No Real-Time Integrations**: Data is ingested via a static seed file rather than real-time webhooks or event streams.
* **Simulated Campaigning**: Campaign rows are marked as `Draft` and do not send real emails, SMS, or app notifications.
* **No Security/Auth**: There are no database user permissions or web login auth keys.
* **No GUI/Frontend**: Interaction is conducted entirely via the PostgreSQL command line.

## 12. Next Development Roadmap
If this project were to be expanded, the next development steps would be:
1. **FastAPI Ingestion Endpoints**: Build endpoints like `POST /events` and `POST /orders` to support dynamic JSON payload ingestion.
2. **Postman Workspace**: Create collections to test these endpoints.
3. **Customer 360 Endpoint**: Write a FastAPI route `/customers/{id}/profile` that aggregates customer info, total spend, and clickstream events in a single API call.
4. **Campaign Outbox Webhook**: Integrate with an API (like SendGrid or Twilio) to send an email or SMS when campaign status changes.
5. **Admin Dashboard**: Build a basic dashboard using React or HTML/JS to trigger data quality checks visually.

## 13. Interview Summary (1-Minute Pitch)
"Hello, I'd like to share my portfolio project: a **Mini CDP for Retail/F&B Customer Segmentation**. I built this project to simulate the exact data integration and troubleshooting scenarios I would face as a Technical Support Executive or CDP Implementation specialist. 

Using PostgreSQL, I designed a schema to unify customer CRM profiles, store transactions, and digital tracking events. I wrote and verified 5 target marketing segments—such as high-value VIPs and cart abandoners—and implemented 7 data quality checks to identify duplicate phone numbers, missing emails, and orphan records. During development, I caught and resolved schema mismatches and ensured the queries handled real-world issues like anonymous pre-login tracking. This project helped me master SQL JOINs, HAVING filters, and EXISTS subqueries, while developing a strong problem-solving mindset for diagnosing client data integration issues."
