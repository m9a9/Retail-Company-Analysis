use customer_behavior
GO
BULK
insert
    customer
from
    "D:\Mahmoud\ANALYSIS PROJECT\Portfolio Projects\Retail-Company-Analysis\Data\Clean\customers_clean.csv" WITH(
        FIRSTROW = 2,
        FIELDTERMINATOR = ',',
        --CSV field delimiter
        ROWTERMINATOR = '\n',
        --Use to shift the control to next row
        TABLOCK
    );

    GO

-- =========================================================================================
--! CUSTOMER EDA ANALYSIS 
--==========================================================================================
--? Q1. What is the overall business snapshot? kpi's
GO
SELECT 
count(*) as total_customers,
sum(purchase_amount) as total_revenue,
round(avg(purchase_amount),2) as avg_purchase_amount,
round(avg(review_rating),2) as avg_rating,
round(avg(previous_purchases),2) as avg_pevious_purchases
FROM customer

--? which product category generate the most revenue 
-- to decide where focus inventory and marketing
select category,
sum(purchase_amount) as total_reveue,
COUNT(*) as total_customers
from customer
group by category

--? top 10 products by revenue ,and it's rating
-- identifies best sellers and checks whether they also satisfy customers.

select top 10 
item_purchased,
COUNT(*) as items_sold,
SUM(purchase_amount) as revenue,
round(avg(review_rating),2) as avg_rating
from customer
GROUP BY item_purchased

--? sales change vs season
-- planning seasonal stock planning and campaign timing
select 
season,
sum(purchase_amount) as revenue,
ROUND(avg(purchase_amount),2) as avg_purchased_amount
from customer
GROUP BY season;

--? which category best sales in each season 
-- shows if seasonality is driven by specific categorie
with season_category as(
    select season,category,SUM(purchase_amount)as revenue
    from customer
    group by season,category
)
select 
season,category,revenue,season_in_rank
from (
    select season,category,revenue,
    RANK()OVER(Partition by season order by revenue desc) as season_in_rank
    from season_category
)t 
where season_in_rank <=2
ORDER BY season ,season_in_rank

--? Discover if discounts increase the amount customers spend
-- tests whether discounts drive higher baskets or just reduce margin

select 
discount_applied,
count(*) total_customers,
SUM(purchase_amount) as total_revenue,
round(avg(purchase_amount),2) as avg_spend,
round(AVG(review_rating),2) as avg_rating
from customer
GROUP BY discount_applied

--? which categories depend on discounts 
--finds where discounts are overused and could be reduced.
select category,COUNT(*) as total_customers,
CONCAT( ROUND(100*SUM(case when discount_applied='yes' then 1 else 0 END) /COUNT(*),1),'%') as discount_usage_pct
from customer
GROUP BY category
ORDER BY discount_usage_pct



