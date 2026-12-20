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
--? Q1. What is the overall business snapshot?

SELECT 
count(*) as total_customers,
sum(purchase_amount) as total_revenue
FROM customer