# HƯỚNG DẪN HIỂU TOÀN BỘ DỰ ÁN — MINI CDP FOR RETAIL/F&B

> Tài liệu này giúp bạn (người làm dự án) hiểu **toàn bộ** dự án từ A đến Z, đủ để
> tự tin nói chuyện trong buổi phỏng vấn cho vị trí **Technical Customer Support
> Executive / CDP Implementation (Fresher)**. Đọc chậm, hiểu từng phần, đừng học vẹt.

---

## 1. Dự án này là gì?

- Đây là một **dự án mô phỏng Mini CDP bằng SQL** (SQL-based Mini CDP simulation).
- CDP = **Customer Data Platform** = nền tảng gom toàn bộ dữ liệu khách hàng về một chỗ.
- Dự án mô phỏng cách một **thương hiệu Retail/F&B** (bán lẻ / đồ ăn thức uống, ví dụ
  một chuỗi trà sữa - cà phê) gom dữ liệu khách hàng từ nhiều nguồn:
  - **CRM** (hồ sơ khách hàng),
  - **POS** (máy bán hàng tại cửa hàng),
  - **Website**,
  - **App điện thoại**.
- Tất cả dữ liệu đó được đưa vào **một database PostgreSQL** gồm 5 bảng, rồi dùng SQL để:
  - chia khách hàng thành các **nhóm (segment)**,
  - chọn nhóm để **gửi campaign marketing**,
  - **kiểm tra chất lượng dữ liệu** (data quality).

> Quan trọng: Đây là **bản mô phỏng học tập (practice/simulation)**, KHÔNG phải một
> hệ thống CDP production thật. Phần này sẽ nhắc lại ở Mục 14.

---

## 2. Dự án này giải quyết vấn đề gì?

Trong thực tế, một thương hiệu Retail/F&B gặp các vấn đề sau:

- **Dữ liệu khách hàng bị rời rạc (siloed)**: cùng một người nhưng cửa hàng có 1 hồ sơ,
  website có 1 hồ sơ, app có 1 hồ sơ — không ai biết đó là cùng một khách.
- **Marketing không biết chọn đúng nhóm khách hàng**: muốn gửi ưu đãi VIP nhưng không
  biết ai là VIP; muốn kéo khách cũ quay lại nhưng không biết ai đã lâu không mua.
- **Support không biết vì sao campaign sai target count**: marketing bảo "có 1000 khách
  VIP" nhưng hệ thống chỉ gửi được 950 — support phải tìm ra lý do.
- **Data team cần kiểm tra dữ liệu thiếu/trùng**: thiếu email, thiếu số điện thoại, hoặc
  2 hồ sơ trùng số điện thoại (thực ra là 1 người).
- **Engineering cần kiểm tra dữ liệu tích hợp có lỗi không**: đơn hàng hoặc sự kiện
  (event) trỏ tới một khách hàng không tồn tại → dữ liệu hỏng.

Dự án này dùng SQL để **trả lời tất cả những câu hỏi trên**.

---

## 3. Vì sao project này phù hợp với JD?

Vị trí Technical Customer Support / CDP Implementation cần các kỹ năng bên dưới, và dự án
chứng minh được từng cái:

| JD Requirement | Project Evidence | Cách giải thích trong phỏng vấn |
|---|---|---|
| **SQL / Data** | 5 segmentation queries + 7 data quality checks, dùng JOIN, GROUP BY, HAVING, EXISTS | "Em viết và chạy thực tế các truy vấn SQL từ cơ bản đến nâng cao trên PostgreSQL." |
| **API / Integration understanding** | Schema gom dữ liệu từ CRM/POS/Website/App; có `anonymous_id` cho tracking trước login | "Em hiểu dữ liệu đến từ nhiều nguồn và phải được hợp nhất, kể cả khách chưa đăng nhập." |
| **CDP** | Toàn bộ dự án mô phỏng một Customer Data Platform | "Em hiểu CDP là nơi gom dữ liệu khách hàng để làm segmentation và campaign." |
| **CRM** | Bảng `customers` chính là dữ liệu CRM | "Bảng customers là hồ sơ khách hàng — phần lõi của CRM." |
| **Marketing Automation** | Bảng `campaigns` + `segments` mô phỏng gửi campaign tự động theo nhóm | "Mỗi segment ánh xạ tới một campaign — đó là ý tưởng của marketing automation." |
| **Campaign setup** | 3 campaigns mẫu (VIP, Win-back, Cart reminder) gắn với segment | "Em biết một campaign cần chọn audience, kênh gửi, và nội dung." |
| **Audience segmentation** | 5 segment: VIP, Inactive, Cart abandoner, Birthday, New | "Em chia khách hàng theo quy tắc kinh doanh bằng SQL." |
| **Event tracking** | Bảng `events` ghi page_view, product_view, add_to_cart, purchase... | "Em hiểu hành vi khách trên web/app được ghi lại thành event." |
| **Data quality checking** | 7 check: thiếu email/phone, trùng phone, orphan record | "Em chủ động kiểm tra dữ liệu sạch trước khi chạy campaign." |
| **Customer support troubleshooting** | DQ queries giải thích vì sao target count sai | "Khi marketing báo lỗi target count, em dùng SQL để tìm nguyên nhân." |

---

## 4. Luồng xử lý thực tế của project

```
CRM / POS / Website / App        (nguồn dữ liệu)
            │
            ▼
customers / orders / events      (gom vào 5 bảng PostgreSQL)
            │
            ▼
segmentation queries             (chia khách thành các nhóm)
            │
            ▼
campaign targeting               (chọn nhóm để gửi ưu đãi)
            │
            ▼
data quality checks              (kiểm tra dữ liệu sạch hay lỗi)
            │
            ▼
support troubleshooting          (giải thích vì sao số liệu sai)
```

Giải thích từng bước bằng tiếng Việt đơn giản:

1. **Nguồn dữ liệu**: Khách mua tại cửa hàng (POS), lướt web, dùng app, được CRM lưu hồ sơ.
2. **Gom vào 5 bảng**: Dữ liệu được đưa vào `customers`, `orders`, `events` (và 2 bảng
   cấu hình `segments`, `campaigns`).
3. **Segmentation**: Dùng SQL để lọc ra "ai là VIP", "ai lâu rồi không mua"...
4. **Campaign targeting**: Lấy danh sách nhóm đó để gửi ưu đãi đúng người.
5. **Data quality checks**: Trước khi gửi, kiểm tra dữ liệu có thiếu/trùng/lỗi không.
6. **Support troubleshooting**: Khi có sự cố (ví dụ gửi thiếu người), dùng SQL truy ra lý do.

---

## 5. Giải thích 5 bảng database

### 5.1. `customers`
- **Lưu gì**: hồ sơ khách hàng — họ tên, số điện thoại, email, giới tính, ngày sinh,
  thành phố, ngày tạo.
- **Vì sao cần**: đây là "danh tính" trung tâm; mọi đơn hàng và hành vi đều gắn về một khách.
- **Thực tế**: đây chính là dữ liệu CRM.
- **Liên quan JD**: CRM, customer profile, identity resolution.

### 5.2. `orders`
- **Lưu gì**: đơn hàng — khách nào mua (`customer_id`), mã đơn, số tiền, kênh (POS/Website/App),
  cửa hàng, thời gian.
- **Vì sao cần**: để tính tổng chi tiêu, độ thường xuyên mua → xác định VIP, khách cũ.
- **Thực tế**: dữ liệu giao dịch từ POS / e-commerce.
- **Liên quan JD**: SQL aggregation, segmentation theo doanh số.

### 5.3. `events`
- **Lưu gì**: hành vi trên web/app — `event_name` (page_view, product_view, add_to_cart,
  purchase, login, click_voucher), nguồn (Website/App), URL, sản phẩm, thời gian.
- **Điểm đặc biệt**: `customer_id` có thể NULL nếu khách **chưa đăng nhập**, khi đó dùng
  `anonymous_id` để theo dõi khách ẩn danh.
- **Vì sao cần**: để biết hành vi (ví dụ thêm vào giỏ nhưng không mua → cart abandoner).
- **Thực tế**: dữ liệu clickstream / tracking SDK.
- **Liên quan JD**: event tracking, behavioral data.

### 5.4. `segments`
- **Lưu gì**: định nghĩa các nhóm khách hàng (tên segment, mô tả, loại quy tắc).
- **Vì sao cần**: làm "catalog" các nhóm để marketing chọn.
- **Thực tế**: trong CDP thật, segment là đối tượng có thể tái sử dụng nhiều campaign.
- **Liên quan JD**: audience segmentation.

### 5.5. `campaigns`
- **Lưu gì**: chiến dịch marketing (tên, kênh Email/SMS/Zalo/Push, segment mục tiêu,
  nội dung, trạng thái Draft/Scheduled/Sent/Cancelled).
- **Vì sao cần**: mô phỏng việc gắn một nhóm khách với một thông điệp gửi đi.
- **Thực tế**: marketing automation tool.
- **Liên quan JD**: campaign setup, marketing automation.

---

## 6. Giải thích seed data (vì sao KHÔNG random)

Seed data có đúng **10 khách hàng**, mỗi người đại diện cho **một tình huống nghiệp vụ cụ thể**.
Dữ liệu được thiết kế có chủ đích để mỗi truy vấn đều có kết quả kiểm chứng được:

| # | Khách hàng | Vai trò (test case) | Dùng để chứng minh |
|---|---|---|---|
| 1 | Nguyen Minh Anh | High-value customer (chi tiêu 6.400.000đ) | Query VIP |
| 2 | Tran Van Binh | Inactive customer (đơn cuối > 60 ngày) | Query khách không hoạt động |
| 3 | Le Hoang Nam | Cart abandoner (add_to_cart nhưng không mua, 0 đơn) | Query bỏ giỏ + khách chưa có đơn |
| 4 | Pham Gia Han | New customer (tạo trong 30 ngày) | Query khách mới |
| 5 | Vo Thanh Lam | Birthday-month (sinh nhật tháng 5) | Query sinh nhật |
| 6 | Dang Minh Chau | Missing email (email NULL) | DQ thiếu email |
| 7 | Bui Quoc Huy | Missing phone (phone NULL) | DQ thiếu số điện thoại |
| 8 | Hoang Bao Ngoc | Duplicate phone 1 (0901999999) | DQ trùng số điện thoại |
| 9 | Phan Duc Khang | Duplicate phone 2 (0901999999) | DQ trùng số điện thoại |
| 10 | Nguyen An Nhien | Normal customer (mua đều, hành vi bình thường) | Đường nền (baseline) so sánh |

> **Vì sao seed data không random?** Vì nếu random, ta không biết kết quả truy vấn đúng
> hay sai. Mỗi khách được "đặt" vào một tình huống → ta biết **chính xác ai phải xuất hiện**
> trong từng query → có thể **kiểm chứng (verify)** logic. Đây cũng là tư duy QA/testing.

---

## 7. Giải thích 5 segmentation queries

### 7.1. High-value customers (Khách VIP)
- **Mục đích business**: tìm khách chi tiêu > 5.000.000đ để tặng ưu đãi VIP.
- **SQL concepts**: `JOIN`, `GROUP BY`, `SUM`, `HAVING`.
- **Expected result**: Nguyen Minh Anh (6.400.000đ).
- **Áp dụng marketing**: làm audience cho campaign "VIP Milk Tea Reward".

### 7.2. Inactive customers (Khách lâu không mua)
- **Mục đích business**: tìm khách > 60 ngày không mua (hoặc chưa mua bao giờ) để kéo lại.
- **SQL concepts**: `LEFT JOIN`, `MAX(order_date)`, `GROUP BY`, `HAVING`, `INTERVAL`, xử lý `NULL`.
- **Expected result**: Tran Van Binh + Le Hoang Nam.
- **Áp dụng marketing**: campaign "Win-back" giảm giá để khách quay lại.

### 7.3. Cart abandoners (Khách bỏ giỏ hàng)
- **Mục đích business**: tìm khách đã `add_to_cart` nhưng chưa `purchase` để nhắc mua.
- **SQL concepts**: `EXISTS` (có add_to_cart) + `NOT EXISTS` (không có purchase) — kiểm tra
  **theo từng khách**, không phải toàn cục.
- **Expected result**: Le Hoang Nam.
- **Áp dụng marketing**: campaign "Cart reminder" nhắc hoàn tất đơn.

### 7.4. Birthday-month customers (Khách sinh nhật trong tháng)
- **Mục đích business**: tặng voucher sinh nhật cho khách có sinh nhật trong tháng hiện tại.
- **SQL concepts**: `EXTRACT(MONTH FROM birthday)`, `CURRENT_DATE`.
- **Expected result**: phụ thuộc tháng chạy. Seed để sinh nhật **tháng 5**; nếu chạy tháng
  khác (ví dụ tháng 6) thì **0 kết quả là ĐÚNG**. File có sẵn một câu demo ép tháng 5 để
  chứng minh logic.
- **Áp dụng marketing**: campaign sinh nhật hàng tháng.

### 7.5. New customers (Khách mới)
- **Mục đích business**: tìm khách đăng ký trong 30 ngày để gửi chào mừng / onboarding.
- **SQL concepts**: `created_at`, `CURRENT_DATE`, `INTERVAL`.
- **Expected result**: Pham Gia Han (và Nguyen An Nhien nằm sát ranh giới 30 ngày).
- **Áp dụng marketing**: campaign welcome / ưu đãi đơn đầu tiên.

---

## 8. Giải thích 7 data quality checks

### 8.1. Missing email
- **Vấn đề**: khách không có email → campaign email âm thầm bỏ qua họ.
- **Vì sao support/data cần check**: giải thích vì sao "số người nhận email" nhỏ hơn dự kiến.
- **SQL concept**: `WHERE email IS NULL OR TRIM(email) = ''`.
- **Thực tế**: kiểm tra độ "liên hệ được" của tệp khách.

### 8.2. Missing phone
- **Vấn đề**: khách không có số điện thoại → SMS/Zalo không gửi được.
- **Vì sao cần**: triệu chứng giống trên nhưng cho kênh SMS/Zalo.
- **SQL concept**: `WHERE phone IS NULL OR TRIM(phone) = ''`.

### 8.3. Duplicate phone (trùng số điện thoại)
- **Vấn đề**: 2 hồ sơ cùng số điện thoại → thường là **một người bị tạo 2 lần**.
- **Vì sao cần**: gây gửi trùng, tính sai chi tiêu, sai identity resolution → đây là vấn đề
  "golden record" cốt lõi của CDP.
- **SQL concept**: `GROUP BY phone HAVING COUNT(*) > 1` (+ câu chi tiết liệt kê 2 hồ sơ).
- **Thực tế**: support gộp (merge) 2 hồ sơ làm một.

### 8.4. Anonymous events (sự kiện ẩn danh)
- **Vấn đề/ý nghĩa**: event có `customer_id` NULL nhưng `anonymous_id` có giá trị → chứng tỏ
  web/app **theo dõi khách trước khi đăng nhập**.
- **Vì sao cần**: nếu con số này tụt về 0 bất thường → **SDK tracking front-end bị hỏng** → tín
  hiệu cho support/engineering.
- **SQL concept**: `WHERE customer_id IS NULL AND anonymous_id IS NOT NULL`.

### 8.5. Customers without orders (Khách chưa có đơn)
- **Vấn đề/ý nghĩa**: khách đã đăng ký nhưng chưa mua → đối tượng tốt cho campaign kích hoạt.
- **Vì sao cần**: vừa để target activation, vừa để kiểm tra import đơn hàng có thiếu không.
- **SQL concept**: `LEFT JOIN ... WHERE o.id IS NULL` (anti-join).

### 8.6. Invalid order customer reference (Đơn trỏ tới khách không tồn tại)
- **Vấn đề**: đơn hàng có `customer_id` không tồn tại → bản ghi mồ côi (orphan).
- **Vì sao cần**: khóa ngoại (FK) thường ngăn lỗi này nên kết quả **mong đợi là 0 dòng**, nhưng
  vẫn là SQL chẩn đoán hữu ích cho hệ thống tắt FK hoặc bảng staging.
- **SQL concept**: `LEFT JOIN ... WHERE o.customer_id IS NOT NULL AND c.id IS NULL`.

### 8.7. Invalid event customer reference (Event trỏ tới khách không tồn tại)
- **Vấn đề**: event có `customer_id` trỏ tới khách đã bị xóa/không tồn tại.
- **Lưu ý quan trọng**: event ẩn danh (`customer_id` NULL) là **hợp lệ**, KHÔNG được tính là lỗi
  → phải có điều kiện `customer_id IS NOT NULL`.
- **SQL concept**: `LEFT JOIN ... WHERE e.customer_id IS NOT NULL AND c.id IS NULL`.

---

## 9. Kiến thức SQL nền tảng cần nắm

| Khái niệm | Ý nghĩa | Xuất hiện ở đâu trong dự án | Cách giải thích khi phỏng vấn |
|---|---|---|---|
| **SELECT** | Chọn cột để lấy ra | Tất cả query | "Lấy dữ liệu cần xem." |
| **WHERE** | Lọc dòng theo điều kiện | DQ missing email/phone | "Lọc dòng thỏa điều kiện." |
| **JOIN** (INNER) | Ghép 2 bảng, chỉ giữ dòng khớp | VIP (customers + orders) | "Ghép khách với đơn hàng của họ." |
| **LEFT JOIN** | Giữ tất cả dòng bảng trái dù không khớp | Inactive, customers-without-orders | "Giữ cả khách không có đơn để phát hiện họ." |
| **GROUP BY** | Gom dòng theo nhóm để tính tổng hợp | VIP, duplicate phone | "Gom theo khách / theo số điện thoại." |
| **HAVING** | Lọc **sau khi** gom nhóm (lọc trên hàm tổng hợp) | VIP (`SUM > 5tr`), duplicate (`COUNT > 1`) | "WHERE lọc dòng, HAVING lọc nhóm." |
| **SUM** | Cộng tổng | Tổng chi tiêu VIP | "Tính tổng tiền khách đã mua." |
| **COUNT** | Đếm số dòng | Đếm số hồ sơ trùng phone | "Đếm số lần xuất hiện." |
| **EXISTS / NOT EXISTS** | Kiểm tra có/không tồn tại bản ghi liên quan | Cart abandoner | "Có add_to_cart NHƯNG không có purchase." |
| **NULL** | Giá trị trống/không biết | thiếu email/phone, anonymous event | "NULL nghĩa là không có dữ liệu, phải xử lý riêng." |
| **INTERVAL** | Khoảng thời gian (vd '60 days') | Inactive, New customers | "Dùng để so sánh mốc thời gian tương đối." |
| **EXTRACT** | Lấy thành phần ngày/tháng/năm | Birthday-month | "Lấy tháng từ ngày sinh để so với tháng hiện tại." |

---

## 10. Kiến thức CDP / MarTech cần nắm

- **CDP là gì?** Customer Data Platform — nền tảng gom **toàn bộ** dữ liệu khách hàng từ nhiều
  nguồn về một nơi, tạo hồ sơ thống nhất, để làm segmentation và kích hoạt campaign.
- **CRM là gì?** Customer Relationship Management — quản lý quan hệ & hồ sơ khách, thiên về
  bán hàng / chăm sóc, dữ liệu chủ yếu do nhân viên nhập.
- **CDP khác CRM thế nào?** CRM tập trung hồ sơ và tương tác do nhân viên nhập; CDP tự động gom
  **dữ liệu hành vi quy mô lớn** (web/app/POS), hợp nhất danh tính (identity resolution), và
  phục vụ marketing automation. Nói ngắn: CRM = quan hệ; CDP = dữ liệu hợp nhất + hành vi.
- **Event tracking là gì?** Ghi lại hành vi người dùng (xem trang, xem sản phẩm, thêm giỏ, mua)
  trên web/app, kể cả khi chưa đăng nhập (qua anonymous_id).
- **Audience segmentation là gì?** Chia khách hàng thành các nhóm theo quy tắc (VIP, khách cũ,
  bỏ giỏ...) để nhắm đúng đối tượng.
- **Campaign setup là gì?** Cấu hình một chiến dịch: chọn audience (segment), chọn kênh
  (Email/SMS/Zalo/Push), soạn nội dung, đặt trạng thái/lịch gửi.
- **Data quality check là gì?** Kiểm tra dữ liệu thiếu, trùng, sai, mồ côi trước khi dùng để
  tránh gửi sai / sót khách.
- **Technical Customer Support trong CDP làm gì?** Hỗ trợ khách hàng doanh nghiệp khi hệ thống
  chạy sai: ví dụ vì sao target count sai, vì sao campaign không gửi, vì sao có khách bị trùng —
  thường dùng **SQL để chẩn đoán** rồi hướng dẫn xử lý.

---

## 11. Project này chứng minh kỹ năng giải quyết vấn đề như thế nào? (STAR)

- **Situation (Bối cảnh)**: SQL ban đầu (được tạo nhanh với hỗ trợ AI) có lỗi cú pháp và lỗi
  đặt tên cột — schema dùng `customers_id` trong khi seed/docs dùng `customer_id`, và còn một
  dòng khóa ngoại trỏ sai cột, khiến `schema.sql` **crash** ngay khi chạy trên PostgreSQL.
- **Task (Nhiệm vụ)**: làm cho toàn bộ pipeline (schema → seed → queries) chạy được trực tiếp,
  và đảm bảo các segment/DQ trả đúng khách hàng kỳ vọng.
- **Action (Hành động)**:
  - Tự **audit** lỗi, xác định đúng nguyên nhân (sai dialect + sai tên cột + FK thừa).
  - Sửa **PostgreSQL compatibility** và chuẩn hóa tên cột về `customer_id`.
  - Thiết kế **seed data theo từng tình huống nghiệp vụ** để kiểm chứng được.
  - **Chạy thật** trên PostgreSQL và đối chiếu kết quả với kỳ vọng.
- **Result (Kết quả)**:
  - 4 file SQL chạy trực tiếp, 0 lỗi; số dòng đúng (customers=10, orders=20, events=41,
    segments=5, campaigns=3).
  - 5 segment + 7 DQ check trả đúng khách hàng kỳ vọng.
  - Học được cách **dùng AI như trợ lý/người review, không copy mù** — con người chịu trách
    nhiệm cuối cùng về tính đúng đắn.

---

## 12. Những gì có thể ghi trong CV

**Bản đầy đủ (Full):**

> **Mini CDP for Retail/F&B — Customer Segmentation & Campaign Automation** — *Personal
> Project | PostgreSQL, SQL*
> - Thiết kế schema PostgreSQL mô phỏng một Mini CDP, hợp nhất hồ sơ khách hàng, lịch sử
>   giao dịch và sự kiện hành vi từ các nguồn rời rạc CRM, POS, Website/App.
> - Tạo seed data gồm 10 tình huống khách hàng thực tế (VIP, khách cũ, bỏ giỏ...) để kiểm
>   chứng logic nền tảng.
> - Viết các truy vấn SQL (JOIN, GROUP BY, HAVING, EXISTS/NOT EXISTS) để tự động hóa
>   segmentation (VIP, Inactive, Cart Abandoner, Birthday, New).
> - Xây 7 truy vấn data quality phát hiện thiếu email/phone, trùng số điện thoại (identity
>   resolution) và bản ghi mồ côi, đảm bảo dữ liệu sạch trước khi chạy campaign.
> - Phát hiện & sửa lỗi schema (sai tên cột FK gây crash), xác minh end-to-end trên PostgreSQL.

**Bản ngắn (Short, 3 gạch đầu dòng):**

> - Thiết kế database PostgreSQL hợp nhất dữ liệu profile, giao dịch và clickstream từ
>   CRM, POS và kênh số.
> - Viết truy vấn segmentation bằng aggregation và correlated subquery để nhắm VIP, khách
>   ngủ đông và khách bỏ giỏ.
> - Phát triển script SQL chẩn đoán chất lượng dữ liệu: trùng hồ sơ, thiếu liên hệ, bản ghi
>   mồ côi để xử lý sự cố gửi campaign.

---

## 13. Cách nói trong phỏng vấn

**Pitch 30 giây (tiếng Việt):**
> "Em làm một dự án cá nhân mô phỏng Mini CDP cho ngành Retail/F&B bằng PostgreSQL. Em gom
> dữ liệu khách từ CRM, POS, Website, App vào 5 bảng, rồi viết SQL để chia nhóm khách như VIP,
> khách bỏ giỏ, và kiểm tra chất lượng dữ liệu như thiếu liên hệ hay trùng số điện thoại. Dự án
> giúp em luyện đúng kỹ năng SQL và tư duy hỗ trợ kỹ thuật cho vị trí này."

**Pitch 1 phút (tiếng Việt):**
> "Em xin giới thiệu dự án cá nhân: Mini CDP cho Retail/F&B. Mục tiêu là mô phỏng các tình
> huống tích hợp dữ liệu và hỗ trợ kỹ thuật thực tế. Dùng PostgreSQL, em thiết kế database hợp
> nhất hồ sơ khách từ CRM, giao dịch từ POS và hành vi từ web/app — kể cả khách chưa đăng nhập
> qua anonymous_id. Em viết và kiểm chứng 5 segment marketing như khách VIP và khách bỏ giỏ, và
> 7 truy vấn data quality để phát hiện thiếu liên hệ, trùng hồ sơ và bản ghi mồ côi. Trong quá
> trình làm, em phát hiện và sửa một lỗi schema khiến database không chạy được, rồi xác minh lại
> toàn bộ trên PostgreSQL. Dự án giúp em vừa nắm SQL nâng cao, vừa rèn tư duy chẩn đoán để hỗ trợ
> khách hàng doanh nghiệp."

**Pitch 1 phút (English):**
> "I built a personal project: a Mini CDP for the Retail/F&B sector using PostgreSQL. The goal
> was to simulate the real data-integration and technical-support scenarios I'll face in this
> role. I designed a database that unifies customer profiles from a CRM, transactions from POS,
> and behavioral events from web and app — including pre-login visitors via an anonymous_id. I
> wrote and verified 5 marketing segments, such as high-value VIPs and cart abandoners, and 7
> data-quality checks that diagnose missing contacts, duplicate profiles, and orphaned records.
> Along the way I found and fixed a schema bug that stopped the database from building, then
> re-verified the whole pipeline on PostgreSQL. This project strengthened both my advanced SQL
> and my diagnostic, support-oriented mindset."

---

## 14. Không được nói quá (Honest limitations)

> Để giữ sự trung thực tuyệt đối, **KHÔNG** được nói những điều sau:
> - **Không** nói đây là một CDP production thật — đây là **mô phỏng local bằng SQL**.
> - **Không** nói đã tích hợp API thật — backend mới chỉ có cấu trúc/placeholder, chưa hiện thực.
> - **Không** nói đã gửi campaign thật — bảng `campaigns` chỉ là dữ liệu tĩnh (Draft), không
>   gửi Email/SMS/Zalo/Push.
> - **Không** nói đã deploy — database chạy **trên máy local**, không host trên cloud.
> - **Không** nói có dashboard / frontend nếu chưa làm.

---

## 15. Nếu được hỏi: "AI làm được hết rồi, em đóng góp gì?"

Trả lời mạnh mẽ và trung thực:

> "Em dùng AI để tăng tốc phần dựng cấu trúc và review ý tưởng, nhưng phần quan trọng là em làm:
> - Em **phát hiện sai dialect SQL** (SQL Server vs PostgreSQL) và **lỗi đặt tên cột**
>   (`customers_id` vs `customer_id`) khiến database không chạy được.
> - Em **kiểm chứng logic bằng cách chạy thật trên PostgreSQL**, không tin tưởng mù quáng output.
> - Em **tự thiết kế các tình huống nghiệp vụ** (10 khách mỗi người một case) và **diễn giải kết
>   quả** — biết ai phải xuất hiện trong từng query và vì sao.
> - Cuối cùng, **em chịu trách nhiệm về tính đúng đắn** của sản phẩm. AI là trợ lý; người quyết
>   định đúng/sai và hiểu nghiệp vụ là em."

> Thông điệp cốt lõi: *Biết dùng AI như một công cụ, đồng thời đủ kiến thức để kiểm tra, sửa lỗi
> và chịu trách nhiệm — đó chính là kỹ năng nhà tuyển dụng cần.*
