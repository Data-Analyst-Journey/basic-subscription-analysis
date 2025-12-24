-- Project: Customer Subscription Analysis
-- Description: Analysing subscriptions by website and time


-- Create clean customers table
CREATE TABLE customers (
    customer_id VARCHAR,
    subscription_date DATE,
    website TEXT
    );
    
-- Import cleaned CSV file
COPY customers(customer_id,
               subscription_date,
               website)
FROM 'D:\Data Analyst\files\NEW PROJECT\customer_clean.csv'
DELIMITER ','
CSV HEADER;

-- Show the rows
SELECT * FROM customers;

-- Count total number of records
SELECT COUNT(*) AS total_records
FROM customers;

-- Number of customers
SELECT COUNT(DISTINCT customer_id) 
AS total_customers
FROM customers;

-- number of dates
SELECT 
    MIN(subscription_date) AS start_date,
    MAX(subscription_date) AS end_date,
    MAX(subscription_date)-MIN(subscription_date) AS date_range_days
FROM customers;    

-- Check if there are any NULL values in important columns
SELECT 
     COUNT(*) AS total_rows,
     COUNT(customer_id) AS customerid_not_null,
     COUNT(subscription_date) AS subscriptiondate_not_null,
     COUNT(website) AS website_not_null
FROM customers; 

-- Find rows with NULL values
SELECT *
FROM customers
WHERE customer_id IS NULL
   OR subscription_date IS NULL
   OR website IS NULL;

-- Check columns date type
SELECT column_name,data_type
FROM information_schema.columns
WHERE table_name='customers'
  AND column_name = 'subscription_date';
  
-- Check unreasonable dates
SELECT *
FROM customers
WHERE subscription_date < '2000-01-01'
    OR subscription_date > CURRENT_DATE;

-- Check duplicated records
SELECT customer_id,subscription_date,
      COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_id,subscription_date
HAVING COUNT(*) > 1;


-- Check unique subscription values
SELECT DISTINCT website
FROM customers
ORDER BY website;
   
-- Normalize website by removing protocol, www, and trailing slash
SELECT 
       LOWER(TRIM(TRAILING '/'
                  FROM REPLACE (REPLACE(
                      REPLACE(website, 'http://',''),'https://',''),
                                'www.','')
                  )
             ) AS normalized_website,
             COUNT(DISTINCT website) AS variations
             FROM customers
             GROUP BY normalized_website
             HAVING COUNT(DISTINCT website) > 1;
-- Count the number of unique customers per subscription date
SELECT subscription_date,
       COUNT(DISTINCT customer_id) AS customer_count
       FROM customers
       GROUP BY subscription_date
       ORDER BY subscription_date;

-- Check the number of rows per date
SELECT subscription_date,
       COUNT(*) AS row_count
       FROM customers
       GROUP BY subscription_date;

-- Check the number of customers per month
SELECT 
     DATE_TRUNC('month',subscription_date) AS month,
     COUNT(DISTINCT customer_id) AS customer_count
     FROM customers
     GROUP BY month
     ORDER BY month;


-- Check the number of customers per year
SELECT 
     DATE_TRUNC('year',subscription_date) AS year,
     COUNT(DISTINCT customer_id) AS customer_per_year
     FROM customers
     GROUP BY year
     ORDER BY year;
     
-- Month-Year column
SELECT 
     DATE_TRUNC('month',subscription_date)
     AS month_year,
     COUNT(DISTINCT customer_id) AS customer_count
     FROM customers
     GROUP BY month_year
     ORDER BY month_year;

-- Number of total subscription
SELECT 
    COUNT(subscription_date) AS total_sub
    FROM customers;
    
-- Number of subscription per website
SELECT website,
COUNT(subscription_date) AS count_subscription
FROM customers
GROUP BY website
ORDER BY count_subscription DESC;

-- Number of subscription per month & website
SELECT DATE_TRUNC('month',subscription_date) AS month,website,
COUNT(subscription_date)
FROM customers
GROUP BY month,website
ORDER BY month;

-- Number of subscription per year & website
SELECT DATE_TRUNC('year',subscription_date) AS year,
COUNT(DISTINCT subscription_date)
FROM customers
GROUP BY year
ORDER BY year;

-- Number of customers per website
SELECT website,
COUNT(DISTINCT customer_id) AS count_customer
FROM customers
GROUP BY website
ORDER BY count_customer;

-- View: number of subscription per website
CREATE VIEW vw_subscription_per_website
AS 
SELECT
    website,
    COUNT(*) AS subscription_count
FROM customers
GROUP BY website;

-- View: number of subscription per month
CREATE VIEW vw_subscription_per_month
AS
SELECT
     DATE_TRUNC('month',subscription_date) AS month,
     COUNT(*) AS subscription_count
FROM customers
GROUP BY DATE_TRUNC('month',subscription_date)
ORDER BY month;

-- View: number of subscription per website per month
CREATE VIEW 
vw_subscription_per_website_month AS
SELECT
     website,
     DATE_TRUNC('month',subscription_date) AS month,
     COUNT(*) AS subscription_count
     FROM customers
     GROUP BY website, DATE_TRUNC('month',subscription_date)
     ORDER BY month, website;
     
-- View: unique customers per website
CREATE VIEW
vw_unique_customers_per_website AS 
SELECT
    website,
    COUNT(DISTINCT customer_id) AS unique_customers
    FROM customers
    GROUP BY website;