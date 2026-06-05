# CV PROJECT BULLETS — Mini CDP for Retail/F&B

Use the following project descriptions for your CV and job applications. Make sure to pick the version that best fits your CV layout.

---

## Version A — Full Version (Detailed)

**Mini CDP for Retail/F&B Customer Segmentation & Campaign Automation**  
*Personal Project | PostgreSQL, SQL, FastAPI Project Structure*

* Designed a PostgreSQL database schema to simulate a Mini Customer Data Platform (CDP), unifying customer profiles, transaction histories, and digital tracking events from fragmented CRM, POS, and Web/App sources.
* Created realistic seed data representing 10 distinct customer test cases (such as high-value, inactive, and cart-abandoned profiles) to validate platform logic.
* Wrote optimized SQL queries using inner/outer JOINs, GROUP BY, HAVING, and correlated subqueries with EXISTS/NOT EXISTS to automate customer segmentation (VIP, Inactive, Cart Abandoner, Birthday, and New customer lists).
* Built diagnostic SQL data quality checks to identify empty contact fields (emails/phones), duplicate phone records (identity resolution issues), and orphaned tables, ensuring data integrity before campaign distribution.
* Documented platform support workflows, including troubleshooting campaign delivery problems and resolving identity resolution failures (merging duplicate profiles).

---

## Version B — Short CV Version (3 Bullets)

**Mini CDP for Retail/F&B Customer Segmentation & Campaign Automation**  
*Personal Project | PostgreSQL, SQL, FastAPI Project Structure*

* Designed a database schema in PostgreSQL to unify retail customer profile, transaction, and clickstream event data from CRM, POS, and digital interfaces.
* Implemented SQL segmentation queries using aggregations and correlated subqueries to target VIPs, inactive shoppers, and online cart abandoners.
* Developed diagnostic SQL scripts to audit data health, flagging duplicate profiles, missing contact info, and orphan rows to troubleshoot failed campaign deliveries.

---

## Version C — English Interview Version (Paragraph Summary)
"I developed a SQL-based Mini Customer Data Platform (CDP) simulation tailored for the Retail/F&B sector. The goal of the project was to show how data from different systems—like in-store POS terminals, CRMs, and website tracking scripts—can be consolidated into PostgreSQL. I designed the database schema, wrote SQL queries to filter specific marketing segments (like cart abandoners and high-value customers), and built diagnostic scripts to catch duplicate accounts and missing contacts. This project simulates the exact data integration and support issues that implementation and support engineers face when setting up marketing automation systems."

---

## Must Not Claim (Checklist for Job Seekers)

> [!CAUTION]
> To maintain absolute honesty during interviews and on your CV, **do not** claim the following:
> * **Do NOT claim a production CDP implementation**: This is a local database simulation and practice repository, not a deployed enterprise system.
> * **Do NOT claim real-time API integrations**: While the project structure has API route placeholders, the code has not been implemented. Data is currently loaded via local SQL scripts.
> * **Do NOT claim actual campaign sending**: The campaigns table is static; no SMS, Email, Zalo, or Push notifications are actually sent.
> * **Do NOT claim a deployed product**: The database runs locally on your computer and is not hosted on a public cloud server (like AWS or GCP).
