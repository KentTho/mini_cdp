# INTERVIEW NOTES — Mini CDP for Retail/F&B

## 1. 30-second Vietnamese Pitch
"Chào anh/chị, em xin giới thiệu về dự án cá nhân của mình là **Mini CDP cho ngành Retail/F&B**. Đây là một hệ thống giả lập Customer Data Platform dùng PostgreSQL để hợp nhất dữ liệu từ CRM, POS và Event tracking trên Website/App. Qua dự án này, em đã tự tay thiết kế schema database, tối ưu hóa các câu lệnh SQL để phân mảnh khách hàng (segmentation) như nhóm VIP, nhóm bỏ giỏ hàng (cart abandoner), đồng thời viết các câu lệnh kiểm thử chất lượng dữ liệu (data quality checks) phục vụ công tác đối soát và sửa lỗi kỹ thuật. Dự án này giúp em tự tin ứng tuyển vào vị trí Technical Support hoặc CDP Implementation nhờ kỹ năng SQL thực tế và tư duy giải quyết sự cố dữ liệu."

## 2. 1-minute Vietnamese Pitch
"Chào anh/chị, em tên là [Tên Bạn], hôm nay em rất vui được chia sẻ về dự án **Mini CDP cho ngành Retail/F&B** mà em đã thực hiện để chuẩn bị cho vai trò Technical Customer Support / CDP Implementation. 

Xuất phát từ bài toán thực tế là dữ liệu khách hàng ngành bán lẻ thường bị phân mảnh giữa CRM, Website, App và máy POS cửa hàng, em đã xây dựng một cơ sở dữ liệu giả lập trên PostgreSQL gồm 5 bảng chính để hợp nhất dữ liệu này. 

Trong dự án, em tập trung vào hai nhiệm vụ cốt lõi phù hợp với JD: 
Thứ nhất là **Phân mảnh khách hàng (Audience Segmentation)**: Em viết các câu lệnh SQL sử dụng JOIN, GROUP BY, và EXISTS để lọc ra các nhóm khách hàng phục vụ chiến dịch marketing như khách hàng VIP có chi tiêu cao, khách hàng đã lâu không mua hàng, hay khách hàng bỏ quên giỏ hàng. 
Thứ hai là **Kiểm soát chất lượng dữ liệu (Data Quality Checks)**: Em xây dựng các kịch bản SQL chẩn đoán lỗi như trùng lặp số điện thoại, khuyết thiếu email hay mất liên kết khóa ngoại. Quá trình làm việc giúp em rèn luyện tư duy hỗ trợ kỹ thuật—hiểu rõ vì sao một chiến dịch gửi đi bị thiếu người nhận và cách chẩn đoán lỗi từ tầng dữ liệu. Em tin những kỹ năng SQL và kiến thức CDP này sẽ giúp em thích ứng nhanh với công việc."

## 3. 1-minute English Pitch
"Hello, I’d like to introduce my personal project: a **Mini CDP for Retail/F&B Customer Segmentation**. I built this project to simulate the real-world data integration and technical support scenarios I will encounter in a Technical Support or CDP Implementation role.

Using PostgreSQL, I designed a database to consolidate customer profiles from CRMs, transactions from store POS systems, and behavioral events from website clickstreams. I wrote and verified 5 crucial marketing segments—such as high-value VIPs, inactive customers, and cart abandoners—and implemented 7 data quality queries to diagnose missing contact details, duplicate accounts, and orphaned records.

During development, I audited the database schema, resolved query compatibility issues, and ensured the segmentation logic handles pre-login anonymous visitor tracking. This project helped me master advanced SQL queries like GROUP BY, HAVING, and correlated subqueries using EXISTS, while building a strong diagnostic mindset to support business clients. I am confident that these skills will allow me to deliver value to your team from day one."

## 4. Why This Project Matches the JD
This project is mapped directly against the core requirements of a Technical Customer Support Executive / CDP Implementation Fresher:
* **SQL/Data Literacy**: JD asks for SQL query skills. This project contains working scripts demonstrating JOINs, subqueries, aggregations, and date arithmetic.
* **CDP & CRM Concept**: JD asks for understanding of marketing tech. This project models customer profiles (CRM), orders (POS/E-commerce), and events (Web SDK), showing how they flow into marketing segments.
* **Event Tracking**: JD asks for digital tracking knowledge. The project models anonymous visitor events using `anonymous_id` and demonstrates how they are tracked before customer registration.
* **Data Quality Checking**: JD asks for data verification. The project includes dedicated check queries for duplicate mobile phones, empty contacts, and missing parent rows.
* **Customer Support Mindset**: JD asks for customer troubleshooting. The SQL diagnostics are written from the perspective of an engineer solving support tickets like "Why did my campaign skip user X?" or "Why did user Y get two SMS messages?"

## 5. SQL Questions and Answers

### Q1: What is the difference between JOIN and LEFT JOIN?
* **Answer**: `JOIN` (Inner Join) returns records only when there is a match in both tables. For example, `customers JOIN orders` returns only customers who have made at least one purchase. `LEFT JOIN` returns all records from the left table (`customers`), and matching records from the right table (`orders`). If there is no match, the right side returns `NULL`. We use `LEFT JOIN` to identify inactive customers or customers who registered but have never placed an order.

### Q2: What is the difference between WHERE and HAVING?
* **Answer**: `WHERE` is used to filter individual database rows *before* any groupings or aggregations are calculated. `HAVING` is used to filter aggregated groups *after* the `GROUP BY` clause has been processed. For example, to find VIPs, we group by customer ID and calculate `SUM(total_amount)`, then use `HAVING SUM(total_amount) > 5000000` to filter the combined results.

### Q3: Explain the purpose of GROUP BY in SQL.
* **Answer**: `GROUP BY` collects data across multiple database rows and groups them by one or more columns (e.g., grouping orders by `customer_id`). This allows us to perform mathematical aggregations—like `SUM` to find lifetime spending, `COUNT` to find order frequency, or `MAX` to find the most recent order date—for each unique group.

### Q4: How do you identify duplicate phone numbers in a customer database?
* **Answer**: To find duplicate phone numbers, we query the `customers` table, group by the `phone` column, and filter for counts greater than one:
```sql
SELECT phone, COUNT(*) 
FROM customers 
WHERE phone IS NOT NULL AND TRIM(phone) <> '' 
GROUP BY phone 
HAVING COUNT(*) > 1;
```
To find the actual profiles containing those duplicate numbers, we use the results of this query as a subquery inside a `WHERE phone IN (...)` clause, which helps support agents locate and merge the accounts.

### Q5: How do you identify inactive customers in SQL?
* **Answer**: We `LEFT JOIN` the `customers` table with the `orders` table, group by customer, and use `HAVING` to find groups where the maximum order date is NULL (never purchased) or is older than a specific timeframe (e.g., 60 days):
```sql
SELECT c.id, c.full_name, MAX(o.order_date) AS last_order
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
GROUP BY c.id, c.full_name
HAVING MAX(o.order_date) IS NULL 
   OR MAX(o.order_date) < CURRENT_DATE - INTERVAL '60 days';
```

### Q6: How do you write a query to identify cart abandoners?
* **Answer**: We use correlated subqueries with `EXISTS` and `NOT EXISTS`. We select customers where an `add_to_cart` event exists in the `events` table, but no `purchase` event exists in `events` and no matching transaction exists in the `orders` table:
```sql
SELECT c.id, c.full_name 
FROM customers c
WHERE EXISTS (
    SELECT 1 FROM events e 
    WHERE e.customer_id = c.id AND e.event_name = 'add_to_cart'
)
AND NOT EXISTS (
    SELECT 1 FROM events e2 
    WHERE e2.customer_id = c.id AND e2.event_name = 'purchase'
)
AND NOT EXISTS (
    SELECT 1 FROM orders o 
    WHERE o.customer_id = c.id
);
```

## 6. CDP Questions and Answers

### Q1: What is a Customer Data Platform (CDP)?
* **Answer**: A CDP is software that consolidates customer data from multiple sources (like CRM, offline POS, websites, and mobile apps) into a single, unified database. It creates a "Customer 360" or "Golden Record" profile for each customer, allowing marketing platforms to build dynamic segments and trigger automated campaigns.

### Q2: What is the difference between a CDP and a CRM?
* **Answer**: A CRM (Customer Relationship Management) system is primarily used to manage manual, direct sales and support interactions, storing customer contact profiles, notes, and sales pipelines. It is usually not built to ingest massive, real-time behavioral clickstream data. A CDP, on the other hand, is built to ingest huge volumes of real-time behavioral events (clicks, page views) and transactional data from *many* systems, unify it, and syndicate it back out to marketing tools.

### Q3: What is event tracking?
* **Answer**: Event tracking is the process of collecting behavioral data as users interact with digital products (websites/apps). When a user clicks a button, views a product, or logs in, an event payload (containing the event name, source, timestamp, and optional product details) is sent to the data server. This tracking can be anonymous (tracked via cookie/device `anonymous_id`) or identified (tracked via authenticated `customer_id`).

### Q4: What is audience segmentation?
* **Answer**: Audience segmentation is the process of dividing a customer database into smaller, targeted cohorts based on shared characteristics. These can be demographic (e.g., age, city), transactional (e.g., high spenders), or behavioral (e.g., viewed a product but did not purchase). Marketing teams use these segments to send personalized campaigns.

### Q5: What is campaign setup?
* **Answer**: Campaign setup refers to configuring marketing messages directed at a specific target audience. It involves choosing the delivery channel (Email, SMS, App Push, Zalo ZNS), writing the message content, linking it to a pre-defined customer segment, and setting the trigger conditions (e.g., immediate trigger when a cart is abandoned, or scheduled for a specific time).

### Q6: What is data quality checking in a CDP?
* **Answer**: Data quality checking is the process of auditing ingested customer data to ensure completeness, accuracy, and consistency. Common data quality checks look for records with missing contact info, duplicate records (identity resolution failure), and orphaned transactions that do not link to any customer. Finding these anomalies is critical to prevent campaigns from bouncing, spamming users, or sending incorrect data.

## 7. Problem-Solving Story (STAR Format)
* **Situation**: While implementing the backend database simulation for the Mini CDP, I encountered a critical compatibility issue. The initial database structure generated by AI aborted during execution. In addition, there was a naming mismatch between the tables: the `orders` table defined a column as `customers_id` (plural), but the foreign key referenced `customer_id` (singular), causing PostgreSQL to throw foreign key errors and block the database setup.
* **Task**: My goal was to fix the schema definition to ensure the database runs successfully locally, align all tables to the canonical design docs, and verify that both the seeding script and the segmentation queries executed correctly without errors.
* **Action**: I conducted a detailed audit of `schema.sql` and `seed.sql`. I mapped the column names across all files, renaming the plural columns (`customers_id`) to the singular form (`customer_id`) in the `orders` and `events` tables. I also updated the foreign key references to match. To verify the change, I built a local test instance in PostgreSQL and executed the schema setup, data seeding, and segmentation scripts in sequence.
* **Result**: I successfully resolved the blocker. The database creation now runs without error, successfully inserting all 10 customer test profiles, 20 orders, and 41 events. All 5 segmentation queries and 7 data quality checks now return the exact target records expected by the business rules, making the portfolio project 100% functional and ready to show to interviewers.

## 8. How I Use AI Responsibly
"I treat AI as a powerful pair-programmer and tutor, but never as a substitute for human verification. In this project, I used AI to outline the structure of the database tables and generate realistic mock data. However, I didn't just copy-paste the output. I carefully audited the code, which allowed me to catch critical SQL constraints and naming mismatches that would have broken the database creation. I also manually checked every single query's execution against my local PostgreSQL database to confirm that the business logic was sound. This hybrid approach allowed me to build the project faster while ensuring I fully understand the underlying code and can explain every line in an interview."
