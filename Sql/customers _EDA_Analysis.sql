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

--? subcribers vs non-subcribers behavior
-- shows whether the subscription program creates more valuable, loyal customers.
select 
subscription_status,
COUNT(*) as customer,
SUM(purchase_amount) as revenue,
round(AVG(purchase_amount),2) as avg_revenue,
ROUND(AVG(previous_purchases),1) as avg_previous_purchase,
round(AVG(review_rating),2) as avg_raing
from customer
group by subscription_status

--? online vs offline performance
select
case when shipping_type='Store Pickup' Then 'Offline' Else 'Online' END as channel,
COUNT(*) as customers,
sum(purchase_amount) as revenue,
round(avg(purchase_amount),2) as avg_revenue,
round(AVG(review_rating),2) as avg_review
from customer
GROUP BY case
    when shipping_type = 'Store Pickup' Then 'Offline'
    Else 'Online'
END ;

--? Which shipping types are the most popular and valuable?
SELECT
    shipping_type,
    COUNT(*) AS customers,
    SUM(purchase_amount) AS revenue,
    ROUND(AVG(purchase_amount), 2) AS avg_amount,
    ROUND(AVG(review_rating), 2) AS avg_rating
FROM
    customer
GROUP BY
    shipping_type
ORDER BY
    revenue DESC;

--? What are the customers  payment preferences?
select payment_method,
COUNT(*) AS customers,
SUM(purchase_amount) AS revenue,
ROUND(AVG(purchase_amount), 2) AS avg_amount,
ROUND(AVG(review_rating), 2) AS avg_rating
from customer
GROUP BY payment_method

--? Is customer satisfaction linked to spending or loyalty ?
select 
case when review_rating < 3 then 'LOW' 
WHEN review_rating < 4 THEN 'Medium'
else 'High'
end as rating,
COUNT(*) as customers,
ROUND(avg(purchase_amount),2) as avg_revenue,
round(AVG(previous_purchases),2) as avg_previous_purchase 

from customer
GROUP BY 
case
    when review_rating < 3 then 'LOW'
    WHEN review_rating < 4 THEN 'Medium'
    else 'High'
end
ORDER BY rating;

--? which categories and products have the lowest customer satisfaction ?
-- highlights quality or expectation problems to fix

select 
TOP 5
category,
item_purchased,
COUNT(*) as customers,
round(avg(review_rating),2) as avg_rating
from customer
GROUP BY category , item_purchased
HAVING COUNT(*) >=30
ORDER BY avg_rating ASC

--? Who are our loyal customers,and how much are they worth ?
-- min previous purchase [1] , max previous purchase[50]
SELECT 
case 
when previous_purchases <=10 then 'NEW'
when  previous_purchases <=25 then 'REGULAR'
WHEN previous_purchases <=40 then 'LOYAL'
ELSE 'VIP'
END as Loyal_segment,
COUNT(*) as customers,
SUM(purchase_amount) as revenue,
round(AVG(purchase_amount),2) as avg_revenue,
CONCAT( ROUND( 100*SUM(purchase_amount)/SUM(SUM(purchase_amount))OVER(),2),' %') as revenue_pct
from customer
GROUP BY case
    when previous_purchases <= 10 then 'NEW'
    when previous_purchases <= 25 then 'REGULAR'
    WHEN previous_purchases <= 40 then 'LOYAL'
    ELSE 'VIP'
END
ORDER BY Loyal_segment

--? Which age groups and genders contribute the most revenue ?
select
age_group,
gender,
COUNT(*) as customers,
SUM(purchase_amount)as revenue

from customer
GROUP BY age_group,gender
ORDER BY revenue DESC 

--? which state generate the most revenue ?
select top 10 location, 
COUNT(*) as customers,
SUM(purchase_amount) as revenue,
ROUND(AVG(purchase_amount),2) as avg_revenue,
RANK()OVER(ORDER BY SUM(purchase_amount) DESC) AS revenue_rank
from customer
GROUP BY location
ORDER BY revenue DESC

--? top 25% spending customer 
WITH ranked AS (
    SELECT
        *,
        NTILE(4) OVER (
            ORDER BY
                purchase_amount DESC
        ) AS spend_quartile
    FROM
        customer
)
SELECT
    CASE
        WHEN spend_quartile = 1 THEN 'Top 25% spenders'
        ELSE 'Others'
    END AS segment,
    COUNT(*) AS customers,
    ROUND(AVG(age), 1) AS avg_age,
    ROUND(AVG(previous_purchases), 1) AS avg_previous_purchases,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN subscription_status = 'Yes' THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        1
    ) AS subscriber_pct,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN discount_applied = 'Yes' THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        1
    ) AS discount_pct
FROM
    ranked
GROUP BY
    CASE
        WHEN spend_quartile = 1 THEN 'Top 25% spenders'
        ELSE 'Others'
    END;






