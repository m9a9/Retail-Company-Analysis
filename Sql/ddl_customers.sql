drop database if EXISTS customers_behavior

create DATABASE customers_behavior


create table customers(
customer_id int PRIMARY KEY,
age int,
gender varchar(10),
item_purchased VARCHAR(50),
category varchar(50),
purchase_amount int,
location varchar(50),
size VARCHAR(5),
color varchar(10),
season VARCHAR(10),
review_rating decimal(2,1),
subscription_status VARCHAR(5),
shipping_type VARCHAR(30),
discount_applied VARCHAR(5),
previous_purchases int,
payment_method VARCHAR(30),
frequency_of_purchases VARCHAR(30),
age_group VARCHAR(20),
purchase_frequency_days int

);

BULK insert customers
from 'D:\Retail Company\Data\Clean\customers_clean.csv'
WITH(
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',  --CSV field delimiter
    ROWTERMINATOR = '\n',   --Use to shift the control to next row
    TABLOCK
    
);


