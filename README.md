# 📦 Olist E-commerce Delivery Analysis: SQL Project

![SQL](https://img.shields.io/badge/SQL-SQLite%20%7C%2015%20Queries-003B57?logo=sqlite&logoColor=white)
![Skills](https://img.shields.io/badge/Skills-CTEs%20%7C%20Window%20Functions-1F4E79)
![Focus](https://img.shields.io/badge/Focus-Delivery%20%26%20Reviews-E8590C)
![Dataset](https://img.shields.io/badge/Data-Olist%20Brazil%20E--commerce-1E9E8F)

Where do deliveries and reviews go wrong? A SQL analysis of a Brazilian online marketplace: 99,441 orders, 112,650 order items and R$15.4 million of sales, written in SQLite with 15 commented queries using JOINs, CTEs and window functions.

**Headline:** only **8.1%** of orders arrive late, but they produce **37.6%** of all 1-star reviews. Late orders average 2.55 stars against 4.28 for on-time orders.

**Why this project stands out**

- ⭐ Works on a **real, 99,441-order marketplace database** (8 tables), not a toy sample
- ⭐ Quantifies a business problem: **8.1% of orders are late, yet they produce 37.6% of all 1-star reviews**
- ⭐ Shows careful analysis habits: minimum group sizes, review-versus-order counting and every data caveat documented

## 📌 Project Overview

Olist connects small online sellers across Brazil to large marketplaces. Its public dataset follows each order from purchase to delivery and review. This project asks one business question:

> **Where do deliveries and reviews go wrong?**

I checked the data first, then wrote 15 queries that answer the question one part at a time: order status, delivery time, the stage that takes longest, late rates by state, month, seller and product category, review scores, freight cost, revenue by state and payment methods.

| | |
|---|---|
| Orders | 99,441 (4 Sep 2016 to 17 Oct 2018) |
| Delivered orders | 96,478 (97.0%) |
| Order items | 112,650 |
| Sales on delivered orders | R$15,419,773.75 (R$13,221,498.11 products + R$2,198,275.64 freight) |
| Customers | 99,441 customer records, in 27 states |
| Sellers | 3,095 |
| Products | 32,951 in 73 categories |
| Reviews | 100,000 |
| Queries | 15, each with a comment that states the question it answers |

All amounts are in **Brazilian reais (R$)**. An order is **late** when it is delivered after the estimated delivery date that the customer was shown at purchase.

## 🛠️ Tools Used

- **SQLite** (the database)
- **DB Browser for SQLite** (writing and running the queries)

## 🧰 Tools and Workflow

| Stage | What I did |
|---|---|
| 1️⃣ Check | Row counts, order status, missing delivery dates, duplicate reviews, orders without items |
| 2️⃣ Analyse | Delivery stages, late rates by state, month and seller, review scores, freight, revenue, payments |
| 3️⃣ Go advanced | CTEs, `LAG` month-over-month, `RANK`, `CASE WHEN` buckets for days late |
| 4️⃣ Document | 15 commented queries, screenshots and a full results PDF |

## 💼 Skills Demonstrated

| Skill | Where it was used |
|---|---|
| Multi-table joins on 8 tables | Orders, items, payments, reviews, customers, sellers, products, category translation |
| Date arithmetic | `JULIANDAY` for delivery stages and days late, `STRFTIME` for monthly trends |
| CTEs and `LAG` | Monthly late rate with month-over-month change (query 6) |
| `CASE WHEN` bucketing | Average review score by days late (query 9) |
| CTEs for rankings | Worst categories and sellers (queries 10 and 11), late share of 1-star reviews (query 13) |
| `RANK` window function | Top customer states by orders and revenue (query 14) |
| Careful filtering | `HAVING` minimum sizes and `COALESCE` for clean, fair comparisons |

## 🖼️ Query Results Preview

### Data check: rows in every table
![Data check: rows in every table](images/query_01_data_check.png)

### Orders by status
![Orders by status](images/query_02_order_status.png)

### Delivery overview
![Delivery overview](images/query_03_delivery_overview.png)

### Average days in each delivery stage
![Average days in each delivery stage](images/query_04_delivery_stages.png)

### Late-delivery rate by customer state
![Late-delivery rate by customer state](images/query_05_late_rate_by_state.png)

### Monthly late rate with month-over-month change (CTE and LAG window function)
![Monthly late rate with month-over-month change](images/query_06_monthly_late_rate.png)

*The screenshot shows the first 12 of 21 rows. The full output is in `Query_Results.pdf`.*

### Review score distribution
![Review score distribution](images/query_07_review_scores.png)

### Average review score for late and on-time orders
![Average review score for late and on-time orders](images/query_08_late_vs_ontime_reviews.png)

### Average review score by days late (CASE WHEN buckets)
![Average review score by days late](images/query_09_days_late_buckets.png)

### 10 worst-reviewed product categories (CTE)
![10 worst-reviewed product categories](images/query_10_worst_categories.png)

### 10 sellers with the highest late rate (CTE)
![10 sellers with the highest late rate](images/query_11_worst_sellers.png)

### Freight cost as a share of product price, by customer state
![Freight cost as a share of product price](images/query_12_freight_by_state.png)

### Share of late orders among 1-star and all other reviews (CTE)
![Share of late orders among 1-star and all other reviews](images/query_13_one_star_vs_late.png)

### Top 10 customer states by orders and revenue (RANK window function)
![Top 10 customer states by orders and revenue](images/query_14_revenue_by_state.png)

### Payment methods
![Payment methods](images/query_15_payment_methods.png)

All 15 queries with their outputs are in [`Query_Results.pdf`](Query_Results.pdf), and the screenshots of every query are in the [`images/`](images/) folder.

## 💡 Key Insights

1. ✅ **97.0% of orders are delivered.** 96,478 of 99,441 orders reached the customer. Cancelled (625) and unavailable (609) orders together are 1.2%.
2. ⏱️ **Most orders arrive early.** Delivery takes 12.6 days on average against 23.7 days promised. 7,826 of 96,470 orders (8.1%) were late, and those arrived 9.6 days after the estimate on average.
3. 🚚 **The carrier leg is the longest wait.** Payment approval takes 0.43 days, the seller takes 2.8 days to hand over the parcel, and the carrier takes 9.3 days to deliver it.
4. 🗺️ **Late rates differ a lot by state.** Maranhão (MA) is worst at 19.7%, then Ceará (CE) 15.3% and Bahia (BA) 14.0%. Rio de Janeiro (RJ) is 13.5% on 12,350 orders, the second-largest market, so it hurts the most customers.
5. 📈 **Late rates spike in certain months.** November 2017, the busiest month with 7,288 delivered orders, jumped 9.0 points to 14.3%. March 2018 was the worst month at 21.4%, and June 2018 the best at 1.4%.
6. ⭐ **Reviews are polarised.** 57.4% of reviews are 5 stars and 11.9% are 1 star. Only 3.2% are 2 stars.
7. 😠 **Late delivery wrecks reviews.** Late orders average 2.55 stars and 46.7% of them get 1 star. On-time orders average 4.28 and only 6.8% get 1 star.
8. 📉 **The damage starts at about 4 days late.** The average score is 3.75 at 1 to 3 days late, but 2.30 at 4 to 7 days, 1.74 at 8 to 14 days and 1.71 beyond 14 days. The share of 1-star reviews rises from 14.2% to 53.6%, 68.0% and 69.5%.
9. 🔗 **Late orders cause a big share of 1-star reviews.** 3,671 of 9,753 1-star reviews (37.6%) come from late orders, against 4.8% of all other reviews.
10. 🛋️ **Office furniture is the weakest category.** It averages 3.48 stars with 26.3% low scores (1 or 2 stars) across 1,273 orders. Bed, bath and table is the biggest weak category: 9,417 orders, 3.87 stars, 19.6% low scores.
11. 🏪 **Some sellers are late far more often than the marketplace.** Among sellers with at least 50 delivered orders, the worst 10 have late rates of 21.2% to 30.1%, against 8.1% overall. Seller 1466 (PR) is highest at 30.1%.
12. 💸 **Freight eats into the price in remote states.** In Maranhão freight is 26.3% of the product price (R$38.26 on R$145.20), against 18.1% in Rio Grande do Sul and 16.6% across all items.
13. 🏙️ **Three states carry the revenue.** São Paulo leads with 40,501 orders (42.0%) and R$5.77 million, then Rio de Janeiro (R$2.06 million) and Minas Gerais (R$1.82 million). The top 3 earn 62.5% of sales.
14. 💳 **Credit cards dominate.** 73.9% of payments are by credit card, with 3.5 instalments on average. Boleto (a Brazilian bank slip) is 19.0%, vouchers 5.6% and debit cards 1.5%.

## 🎯 Recommendations

- Fix the carrier leg first. It takes 9.3 of the roughly 12.5 days, and the states with the highest late rates (MA, CE, BA) need better carrier coverage or more realistic delivery estimates.
- Contact customers before an order passes 3 days late. Scores fall from 3.75 to 2.30 between the 1 to 3 day and 4 to 7 day groups, so early contact, a coupon or a refund offer is most valuable there.
- Prepare for peak months. Late rates reached 14.3% in November 2017 and 21.4% in March 2018, so extra carrier capacity and earlier cut-offs would help.
- Review the sellers and categories with the worst records. Sellers above 20% late and categories such as office furniture have the most to gain from coaching or stricter handling rules.
- Show customers in remote states the freight cost early. It is 26.3% of the price in Maranhão against 16.6% overall.

## ⚠️ Limitations

- The link between late delivery and low reviews is an **association**. Other causes (product quality, wrong item) are not measured here.
- The data covers **September 2016 to October 2018** and is a sample of one marketplace, so the findings describe this dataset only. Amounts are in Brazilian reais and are not adjusted for inflation.
- The `order_reviews` table has 100,000 reviews for 99,441 orders (555 orders have more than one review). The review queries count **reviews**, not orders, so Query 8 has 97,007 reviews for 96,470 delivered orders.
- **8 delivered orders have no delivery date** and are left out of the delivery measures (96,478 becomes 96,470).
- **775 orders have no order items** (for example cancelled or unavailable orders), so they do not appear in product, seller, freight or revenue queries.
- **610 products have no category** and are left out of Query 10. An order with items from several categories counts once in each.
- Query 6 leaves out months with fewer than 100 delivered orders (September to December 2016 and September to October 2018), and Queries 5, 11 and 12 use minimum sizes (500 orders, 50 orders and 500 items) so that small groups do not distort the rankings.
- I changed the original files to make them easier to share (see Dataset).

## 🧹 Data Checks

| Check | Result |
|---|---|
| Tables and rows | Orders 99,441, Order items 112,650, Payments 103,886, Reviews 100,000, Customers 99,441, Sellers 3,095, Products 32,951, Category translation 71 |
| Date range | Orders from 4 Sep 2016 to 17 Oct 2018 |
| Order status | 8 statuses; 96,478 delivered, 1,107 shipped, 625 canceled, 609 unavailable, 314 invoiced, 301 processing, 5 created, 2 approved |
| Delivered orders without a delivery date | 8 (left out of delivery measures) |
| Delivery before purchase | 0 orders |
| Orders with more than one review | 555 (review queries count reviews, not orders) |
| Orders with no order items | 775 |
| Products without a category | 610 (left out of Query 10) |
| Orders without a review | 0 |

## 🧠 SQL Skills Used

`JOIN`, `LEFT JOIN`, `GROUP BY`, `HAVING`, aggregate functions, `CASE WHEN`, subqueries, CTEs (`WITH`), window functions (`RANK`, `LAG`), `COALESCE`, `UNION ALL`, `STRFTIME` and `JULIANDAY` date functions.

## ▶️ How to Run

1. Install [DB Browser for SQLite](https://sqlitebrowser.org/) (free).
2. Unzip `olist.zip` to get `olist.db`. It is supplied zipped because the database is 31.8 MB.
3. Open `olist.db` with **Open Database**.
4. Go to the **Execute SQL** tab and open `queries.sql`, or copy one query at a time.
5. Select a query and run it with `Ctrl + Enter`.

## 📁 Project Structure

```
sql-olist-ecommerce-delivery-analysis/
├── README.md
├── queries.sql
├── olist.zip
├── Query_Results.pdf
└── images/
    ├── query_01_data_check.png
    ├── query_02_order_status.png
    ├── query_03_delivery_overview.png
    ├── query_04_delivery_stages.png
    ├── query_05_late_rate_by_state.png
    ├── query_06_monthly_late_rate.png
    ├── query_07_review_scores.png
    ├── query_08_late_vs_ontime_reviews.png
    ├── query_09_days_late_buckets.png
    ├── query_10_worst_categories.png
    ├── query_11_worst_sellers.png
    ├── query_12_freight_by_state.png
    ├── query_13_one_star_vs_late.png
    ├── query_14_revenue_by_state.png
    └── query_15_payment_methods.png
```

| File | What it is |
|---|---|
| `queries.sql` | 15 commented queries: data check, order status, delivery overview, delivery stages, late rate by state and month, review scores, late versus on-time reviews, days-late buckets, worst categories and sellers, freight cost, revenue by state, payment methods |
| `olist.zip` | The SQLite database (unzip to get `olist.db`) |
| `Query_Results.pdf` | Every query with its output |
| `images/` | Screenshots of each query run in DB Browser for SQLite |

## 📚 Dataset

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), published by Olist on Kaggle under the **CC BY-NC-SA 4.0** licence (non-commercial, share alike). The data is real and was anonymised by Olist.

Changes I made to the original CSV files:

- Loaded the files into one SQLite database.
- Replaced the long text IDs with sequential integers (the relationships between tables are unchanged).
- Removed the review comment text and kept only the score and dates.
- Did not include the geolocation file.
- Kept only the product ID and category columns of the products table.
- Zipped the database, because GitHub's web upload limit is 25 MB per file.

This repository's data and results are shared under the same **CC BY-NC-SA 4.0** licence and are for non-commercial use.

## 👤 Author

**Imanathul Reyyan**, BSc Applied Data Analytics, University of Colombo

🌐 [Portfolio](https://imanathulreyyan.github.io) | 💼 [LinkedIn](https://www.linkedin.com/in/imanathul-reyyan)

*Project 9 of 19 in my data analytics portfolio (Excel → SQL → Power BI → combined projects).*
