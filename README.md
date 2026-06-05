# Mini CDP for Retail/F&B Customer Segmentation & Campaign Automation

## 1. Project Summary
This project is a SQL-based Mini Customer Data Platform (CDP) simulation designed for the Retail and Food & Beverage (F&B) sectors. It focuses on how customer profile, order, and behavioral data from multiple sources are consolidated into a relational database (PostgreSQL), segmented for automated marketing, and audited for data quality issues. It serves as a practical, portfolio-ready demonstration of SQL scripting, database design, and data integration concepts tailored for technical support and platform implementation roles.

## 2. Why This Project Matters
In modern Retail/F&B, brands collect customer data from various siloed touchpoints: Point of Sale (POS) terminals in brick-and-mortar stores, e-commerce websites, mobile apps, and Customer Relationship Management (CRM) databases. 
* **The Silo Problem**: Because these systems operate independently, a customer’s physical purchase, website cart addition, and CRM record exist as disconnected data points.
* **The Business Impact**: Without data unification, marketing teams cannot target campaigns effectively (e.g., sending a coupon to a customer who just abandoned their cart online), and customer support teams cannot troubleshoot data discrepancies or customer complaints (e.g., "Why did I not receive my VIP birthday reward email?").
* **The Solution**: This Mini CDP acts as a central repository, resolving identity data, segmenting customers based on behavior and history, and running automated diagnostic queries to ensure campaigns reach the right audience.

## 3. Target Role Alignment
This portfolio project is specifically aligned with the requirements of a **Technical Customer Support Executive** or a **CDP Implementation Fresher**. It demonstrates hands-on skills in:
* **SQL/Data Literacy**: Writing and reading complex queries to analyze records and pull customer segments.
* **CDP & CRM Concepts**: Understanding customer identity resolution, behavioral tracking, and golden record principles.
* **Marketing Automation & Campaign Setup**: Simulating how segments feed directly into marketing channels (Email, SMS, Zalo, Push notifications).
* **Audience Segmentation & Event Tracking**: Structuring and filtering user behaviors like page views, logins, and cart actions.
* **Data Quality & Support Mindset**: Troubleshooting common technical problems, such as missing contact info, duplicate profiles, or orphan records, which lead to failed campaign deliveries.

## 4. Real-World Scenario
We simulate a fictional Retail/F&B brand: **"Boba & Bites"** (a nationwide bubble tea and snack chain).
* **CRM Ingestion**: The CRM platform syncs baseline customer profiles (names, contact details, birthdays).
* **POS & Digital Sales Ingestion**: The offline POS system (physical stores) and online platforms (Website & Mobile App) stream order transactions.
* **Behavioral Event Ingestion**: The Website and Mobile App run tracking SDKs that send event logs (e.g., log in, view product, add to cart) before and after users authenticate.
* **Marketing Execution**: The Marketing team defines segments (e.g., Cart Abandoners) to target with automated messages.
* **Technical Support**: A support engineer uses diagnostic SQL to research why a specific customer did not qualify for a discount code or why a campaign skipped certain profiles.

## 5. Database Design
The simulation database is built with 5 core tables in PostgreSQL:

### 1. `customers`
* **Purpose**: Represents the "unified customer profile" (the master record).
* **Key Fields**: `id` (Primary Key), `full_name`, `phone`, `email`, `gender`, `birthday`, `city`, `created_at`, `updated_at`.
* **Why it matters**: It is the center of the database. Contacts (phone/email) are nullable to represent real-world incomplete data ingestion, and phone numbers are not unique in this phase to allow for duplicate identity resolution scenarios.

### 2. `orders`
* **Purpose**: Stores transaction records across all buying channels.
* **Key Fields**: `id`, `customer_id` (Foreign Key referencing `customers.id`), `order_code` (Unique), `total_amount` (numeric, > 0), `channel` (POS, Website, App), `store_name`, `order_date`.
* **Why it matters**: Financial and recency data is extracted here to calculate customer value (RFM - Recency, Frequency, Monetary metrics) for loyalty campaigns.

### 3. `events`
* **Purpose**: Tracks granular user behavior logs on digital interfaces.
* **Key Fields**: `id`, `customer_id` (Nullable), `anonymous_id` (Nullable), `event_name` (page_view, product_view, add_to_cart, purchase, login, click_voucher), `event_source` (Website, App), `page_url`, `product_name`, `event_time`.
* **Why it matters**: Captures intent. Allowing `customer_id` to be NULL represents anonymous pre-login tracking (identified by an `anonymous_id`), which is crucial for cart abandonment segmentation.

### 4. `segments`
* **Purpose**: Stores definitions and metadata of dynamic marketing audiences.
* **Key Fields**: `id`, `segment_name`, `description`, `rule_type`.
* **Why it matters**: Maps target logic (e.g., "High-value customers") to concrete, repeatable query structures.

### 5. `campaigns`
* **Purpose**: Simulates outbound marketing communications targeted at specific segments.
* **Key Fields**: `id`, `campaign_name`, `channel` (Email, SMS, Zalo, Push), `segment_name`, `message`, `status` (Draft, Scheduled, Sent, Cancelled).
* **Why it matters**: Demonstrates how data segments are activated. A campaign pulls its audience from a corresponding segment, and support can verify if the campaign status is updated correctly.

## 6. Data Flow
The logical pipeline of customer behavioral data, transaction data, and support auditing flows as follows:

```text
  [POS Store]     [E-Commerce Website]      [Mobile App]     [CRM System]
       │                   │                      │                │
       ▼                   ▼                      ▼                ▼
┌──────────────────────────────────────────────────────────────────────────┐
│                             Database Ingestion                           │
│     (Inserts unified data into customers, orders, and events tables)      │
└────────────────────────────────────┬─────────────────────────────────────┘
                                     │
                                     ▼
                      ┌──────────────┴──────────────┐
                      │    PostgreSQL Database      │
                      └──────────────┬──────────────┘
                                     │
         ┌───────────────────────────┴───────────────────────────┐
         ▼                                                       ▼
┌─────────────────────────────────┐             ┌──────────────────────────────────┐
│     SQL Audience Segmentation    │             │       Data Quality Checks        │
│  (Calculates marketing cohorts) │             │ (Surfaces anomalies & duplicates)│
└────────────────┬────────────────┘             └────────────────┬─────────────────┘
                 │                                               │
                 ▼                                               ▼
┌─────────────────────────────────┐             ┌──────────────────────────────────┐
│       Campaign Targeting        │             │      Support Troubleshooting     │
│   (SMS, Email, Push, Zalo)      │             │  (Investigates delivery issues)  │
└─────────────────────────────────┘             └──────────────────────────────────┘
```

## 7. Key SQL Features
To process data, this project showcases core and advanced PostgreSQL capabilities:
* **`JOIN` (Inner Join)**: Unifies `customers` and `orders` to aggregate total spending for customers who have made purchases.
* **`LEFT JOIN`**: Retains all customer records even if they have never purchased or logged an event (essential for finding inactive users or identifying customers with missing orders).
* **`GROUP BY` & `HAVING`**: Groups transaction data by customer and applies aggregations, filtering groups based on total calculations (e.g., isolating spend > 5,000,000 VND).
* **`EXISTS` & `NOT EXISTS`**: Correlates subqueries to target customer behaviors (e.g., locating profiles that have `add_to_cart` events but no subsequent `purchase` event or orders).
* **`INTERVAL` Arithmetic**: Calculates time offsets (e.g., filtering orders placed more than `60 days` ago or accounts created within `30 days`).
* **`EXTRACT` Function**: Isolates the month from dates (`birthday` and `CURRENT_DATE`) to identify birthday-month cohorts.
* **`NULL` Handling**: Diagnoses data ingestion gaps using `IS NULL`, `IS NOT NULL`, and `TRIM` to detect blank or empty inputs.

## 8. Customer Segmentation Queries
Implemented in [segmentation_queries.sql](file:///e:/Java_Backend/Antomi/mini-cdp-retail-fnb/sql/segmentation_queries.sql):
1. **High-Value Customers**: Finds VIPs with lifetime spend > 5,000,000 VND using `SUM` and `HAVING` on orders.
2. **Inactive Customers**: Filters for customers whose last order was > 60 days ago or who have never placed an order, combining `LEFT JOIN` and `HAVING` constraints.
3. **Cart Abandoners**: Uses correlated `EXISTS` and `NOT EXISTS` checks to pinpoint customers with an `add_to_cart` event who have no `purchase` event and no transaction in the orders table.
4. **Birthday-Month Customers**: Matches the month of `birthday` with the current calendar month.
5. **New Customers**: Captures customers registered within the last 30 days (`created_at >= CURRENT_DATE - INTERVAL '30 days'`).

## 9. Data Quality Checks
Implemented in [data_quality_checks.sql](file:///e:/Java_Backend/Antomi/mini-cdp-retail-fnb/sql/data_quality_checks.sql):
1. **Missing Email**: Flags accounts without emails, which causes Email campaign failures.
2. **Missing Phone**: Flags accounts without phone numbers, blocking SMS/Zalo reachability.
3. **Duplicate Phone**: Identifies profiles sharing the same phone number (a key issue in identity resolution, requiring record merging).
4. **Anonymous Events**: Tracks behavioral actions where `customer_id` is null but `anonymous_id` is present, verifying that the web tracking script is active and running.
5. **Customers Without Orders**: Flags profiles that registered but never bought anything (useful for welcome-discount activation).
6. **Invalid Customer References**: Identifies orphaned orders or events that point to non-existent `customer_id` keys (ensuring referential integrity).

## 10. How to Run
To run the simulation and run queries locally, follow these steps:

### Prerequisites
Make sure PostgreSQL is installed and running, and the database `mini_cdp_db` is created.
You can configure credentials (default is host: `localhost`, port: `5432`, user: `admin`, password: `123456` as in `.env.example`).

### CLI Commands
Execute the scripts in order using the PostgreSQL CLI (`psql`):

```bash
# 1. Create the database tables
psql -h localhost -p 5432 -U admin -d mini_cdp_db -f sql/schema.sql

# 2. Populate tables with realistic mock data
psql -h localhost -p 5432 -U admin -d mini_cdp_db -f sql/seed.sql

# 3. Run the customer segmentation queries
psql -h localhost -p 5432 -U admin -d mini_cdp_db -f sql/segmentation_queries.sql

# 4. Run the data quality diagnostic checks
psql -h localhost -p 5432 -U admin -d mini_cdp_db -f sql/data_quality_checks.sql
```

## 11. What I Learned
Through this project, I have developed a deep, first-person understanding of:
* **Relational Database Design**: How to model 1-to-many relationships (customers to orders/events) and ensure referential integrity constraints while remaining flexible enough to ingest incomplete raw data.
* **The CDP Data Mindset**: Realizing that raw event streams (e.g., website page views) require structural links (`customer_id` stitching) to profiles to make them valuable for business applications.
* **Support Troubleshooting**: I learned to look at SQL queries not just as backend tools, but as vital diagnostics. Identifying duplicate phone numbers or missing contact details helps answer support tickets regarding why marketing emails or coupons were not delivered.
* **AI-Assisted Workflow & Human Verification**: While I used AI to outline structures and review scripts, I had to review the PostgreSQL syntax myself, correct issues (such as fixing column naming mismatches in schema definitions), and ensure the business logic matched the specific database constraints of PostgreSQL.

## 12. Honest Limitations
This is a simulation and learning repository. It is important to note:
* **No Backend APIs**: There are no active REST APIs or FastAPI endpoints implemented in Python at this phase.
* **No Real CDP Integration**: There is no live connection to third-party CDPs (such as Salesforce, Segment, or HubSpot).
* **No Real Campaign Outbox**: Campaign statuses are updated as simulated rows only. No actual Emails, SMS, Zalo messages, or Push notifications are sent.
* **No Authentication or Authorization**: The database runs locally without user login portals or role access checks.
* **No Frontend Interface**: There is no graphical user dashboard or customer profile interface.

## 13. Future Improvements
To advance the project, the planned roadmap includes:
1. **FastAPI CRUD Endpoints**: Create FastAPI routes to allow manual ingestion of customers, orders, and events.
2. **Postman Collection**: Develop a Postman folder to test JSON request payloads for event ingestion.
3. **Customer 360 API**: Build an endpoint that returns a unified JSON representation of a customer’s details, transaction history, and behavioral logs.
4. **Campaign Target API**: Build an endpoint that triggers the segmentation queries and returns a lists of target emails/phones.
5. **Web Dashboard**: Create a simple React frontend to view customer tables and click buttons to trigger quality checks.
6. **Automated Unit Tests**: Write Pytest cases for SQL logic checks and ingestion validations.
