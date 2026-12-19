# Retail Customer Behavior Analytics (SQL)

> End-to-end analysis of 3,900 retail customers to understand what drives spending, satisfaction, and repeat purchases.

## 1. Business Problem

A leading retail company wants to better understand its customers' shopping behavior in order to improve sales, customer satisfaction, and long-term loyalty. Management has noticed changes in purchasing patterns across demographics, product categories, and sales channels (online vs. offline), and wants to know which factors (discounts, reviews, seasons, payment preferences) drive consumer decisions and repeat purchases.

## 2. Dataset

| Item | Detail |
|---|---|
| File | `data/clean/customers_clean.csv` |
| Size | 3,900 rows x 19 columns (1 row = 1 customer) |
| Scope | 50 US states, 4 categories, 25 products |
| Key fields | `purchase_amount`, `category`, `season`, `discount_applied`, `subscription_status`, `shipping_type`, `payment_method`, `review_rating`, `previous_purchases`, `purchase_frequency_days`, `age_group` |

**Limitations (stated up front):** the data has no date column (so seasonality is analyzed by `season`), no cost/profit column (so the analysis is revenue-based), and no explicit sales-channel column. Channel is derived: `Store Pickup` = offline, all other shipping types = online.

## 3. Data Cleaning (Python / Pandas)

- Column names standardized to `snake_case`.
- 37 missing `review_rating` values filled with the **median rating of their category**.
- Duplicate-meaning labels merged (Fortnightly = Bi-Weekly, Quarterly = Every 3 Months) and converted into a numeric `purchase_frequency_days` column (7 / 14 / 30 / 90 / 365).
- `promo_code_used` removed because it was identical to `discount_applied`.
- New feature `age_group`: Young Adult (18-31), Adult (32-44), Middle-aged (45-57), Senior (58-70).
- Result: no nulls, no duplicates.

## 4. Business Questions Answered (SQL)

All queries are in [`sql/02_business_questions.sql`](sql/02_business_questions.sql). Table creation is in [`sql/01_create_table.sql`](sql/01_create_table.sql).

| # | Question | SQL techniques |
|---|---|---|
| Q1 | Overall business snapshot (KPIs) | Aggregations |
| Q2 | Revenue by category | GROUP BY, window `SUM() OVER()` |
| Q3 | Top 10 products and their ratings | GROUP BY, ORDER BY, LIMIT |
| Q4 | Sales by season | Aggregations |
| Q5 | Best categories in each season | CTE, `RANK() OVER (PARTITION BY)` |
| Q6 | Do discounts raise spending? | Aggregations |
| Q7 | Which categories rely on discounts? | `CASE WHEN` |
| Q8 | Subscribers vs non-subscribers | Aggregations |
| Q9 | Online vs offline channel | Derived channel with `CASE WHEN` |
| Q10 | Shipping types compared | Aggregations |
| Q11 | Payment preferences | Window functions |
| Q12 | Satisfaction vs spending and loyalty | Rating bands with `CASE WHEN` |
| Q13 | Lowest-rated products | `HAVING` |
| Q14 | Loyalty segments and revenue share | Segmentation, window functions |
| Q15 | Purchase frequency vs spend | Aggregations |
| Q16 | Revenue by age group and gender | Multi-column GROUP BY |
| Q17 | Top 10 states by revenue | `RANK()` |
| Q18 | Profile of top-spending customers | CTE, `NTILE(4)` |

## 5. Key Findings

**Snapshot:** 3,900 customers generated **$233,081** in revenue, with an average purchase of **$59.76** and an average rating of **3.75 / 5**.

1. **Clothing carries the business.** Clothing is 44.7% of revenue and Accessories 31.8%. Outerwear is only 7.9% and has the lowest average purchase ($57.17).
2. **Fall is the strongest season** ($60.0K revenue, $61.56 average purchase). Summer is the weakest ($55.8K). Clothing ranks first in every season.
3. **Discounts do not lift basket size.** 43% of customers used a discount, yet they spent slightly less on average ($59.28 vs $60.13) with the same rating. Discounts reduce margin without increasing spend.
4. **The subscription program is not differentiating customers.** Subscribers (27% of customers) spend $59.49 vs $59.87 for non-subscribers, with almost the same loyalty (26.1 vs 25.1 previous purchases) and identical ratings.
5. **Offline is small but equal in quality.** Store Pickup brings 16.7% of revenue with the same average purchase as online ($59.89 vs $59.74).
6. **Satisfaction shows only a weak link to spending.** Customers rating 4.0+ spend $60.52 vs $58.51 for those below 3.0 (about +3%). Standard Shipping has the highest rating (3.82); Shirt (3.62) and Jeans (3.65) are the lowest-rated products.
7. **Loyalty is concentrated in the middle.** Regular and Loyal customers (11-40 previous purchases) bring 59.6% of revenue. VIPs (41-50) are 20% of revenue from 765 customers.
8. **Payment and purchase frequency barely matter.** Payment methods split almost evenly (15.7%-17.4%), and customers who buy weekly do not spend more per purchase than annual buyers.
9. **Audience skew:** 68% of customers are male, and Young Adult males are the largest revenue group ($42.0K).

> **Overall takeaway:** average spend is remarkably stable (around $60) across discounts, subscription, channel, payment and frequency. No single factor strongly drives order value, so growth is more likely to come from **customer count, repeat purchase frequency and category mix** than from changing the basket size.

## 6. Recommendations

1. **Re-evaluate the discount strategy.** Discounts reach 43% of customers without raising spend. Test targeted discounts (e.g. only for new or lapsing customers) through an A/B test and measure margin impact.
2. **Redesign the subscription benefits.** Subscribers behave like everyone else, so add benefits that change behavior (free shipping thresholds, early access, loyalty points).
3. **Grow Outerwear.** It is the smallest and lowest-value category. Run pre-Fall and pre-Winter campaigns to capture seasonal demand.
4. **Invest in the Fall season** with stock and marketing, and add Summer promotions to lift the weakest quarter.
5. **Protect the Regular-to-Loyal segment** (59.6% of revenue) with retention campaigns, and create a clear path from Loyal to VIP.
6. **Fix quality perception** for the lowest-rated items (Shirt, Jeans, Blouse) and learn from Standard Shipping's higher satisfaction.
7. **Broaden the audience.** Female customers are only 32% of the base with a similar average spend, so targeted campaigns can add volume.

## 7. Tools

SQL (PostgreSQL / MySQL compatible; queries validated on SQLite), Python (Pandas) for cleaning, Power BI for the dashboard (next step).

## 8. Project Structure

```
retail-customer-analytics/
├── data/
│   └── clean/customers_clean.csv
├── sql/
│   ├── 01_create_table.sql
│   └── 02_business_questions.sql
├── docs/
├── dashboard/        (Power BI - coming next)
└── README.md
```

## 9. How to Reproduce

1. Run `sql/01_create_table.sql` in your database.
2. Import `data/clean/customers_clean.csv` into the `customers` table.
3. Run `sql/02_business_questions.sql` query by query.
