-- E-Commerce Sales Analytics Project
-- MySQL 8+

CREATE DATABASE IF NOT EXISTS ecommerce_analytics;
USE ecommerce_analytics;

DROP TABLE IF EXISTS ecommerce_sales;
CREATE TABLE ecommerce_sales (
    Order_ID VARCHAR(20) PRIMARY KEY,
    Product VARCHAR(100),
    Category VARCHAR(100),
    Quantity INT,
    Price DECIMAL(12,2),
    City VARCHAR(100),
    Date DATE,
    Revenue DECIMAL(14,2)
);

-- Import the CSV into ecommerce_sales using your SQL client.
UPDATE ecommerce_sales SET Revenue = Quantity * Price;

-- Data quality
SELECT COUNT(*) total_rows, COUNT(DISTINCT Order_ID) unique_orders,
       SUM(Quantity) total_units, SUM(Revenue) total_revenue,
       AVG(Revenue) avg_order_revenue
FROM ecommerce_sales;

SELECT Order_ID, COUNT(*) duplicate_count
FROM ecommerce_sales GROUP BY Order_ID HAVING COUNT(*) > 1;

-- Category performance
SELECT Category, SUM(Revenue) Revenue, SUM(Quantity) Units
FROM ecommerce_sales GROUP BY Category ORDER BY Revenue DESC;

-- Product performance
SELECT Product, SUM(Revenue) Revenue, SUM(Quantity) Units
FROM ecommerce_sales GROUP BY Product ORDER BY Revenue DESC;

-- City performance
SELECT City, SUM(Revenue) Revenue, SUM(Quantity) Units
FROM ecommerce_sales GROUP BY City ORDER BY Revenue DESC;

-- Monthly trend
SELECT DATE_FORMAT(Date,'%Y-%m') Month, SUM(Revenue) Revenue, SUM(Quantity) Units
FROM ecommerce_sales GROUP BY DATE_FORMAT(Date,'%Y-%m') ORDER BY Month;

-- Top 5 products: CTE + window function
WITH product_sales AS (
    SELECT Product, SUM(Revenue) Revenue
    FROM ecommerce_sales GROUP BY Product
),
ranked AS (
    SELECT Product, Revenue,
           DENSE_RANK() OVER(ORDER BY Revenue DESC) Revenue_Rank
    FROM product_sales
)
SELECT * FROM ranked WHERE Revenue_Rank <= 5 ORDER BY Revenue_Rank;

-- Category revenue share: CTE + window function
WITH category_sales AS (
    SELECT Category, SUM(Revenue) Revenue
    FROM ecommerce_sales GROUP BY Category
)
SELECT Category, Revenue,
       ROUND(100*Revenue/SUM(Revenue) OVER(),2) Revenue_Share_Pct
FROM category_sales ORDER BY Revenue DESC;

-- High-value orders: CTE + subquery
WITH order_summary AS (
    SELECT Order_ID, Product, Category, City, Revenue
    FROM ecommerce_sales
)
SELECT * FROM order_summary
WHERE Revenue > (SELECT AVG(Revenue) FROM order_summary)
ORDER BY Revenue DESC;

-- KPI query
SELECT ROUND(SUM(Revenue),2) Total_Revenue,
       COUNT(DISTINCT Order_ID) Total_Orders,
       SUM(Quantity) Total_Units,
       ROUND(SUM(Revenue)/COUNT(DISTINCT Order_ID),2) Average_Order_Value
FROM ecommerce_sales;

-- BI-ready view
CREATE OR REPLACE VIEW vw_sales_analytics AS
SELECT Order_ID, Product, Category, Quantity, Price, City, Date, Revenue,
       YEAR(Date) Sales_Year, MONTH(Date) Sales_Month,
       DATE_FORMAT(Date,'%Y-%m') Sales_Month_Year
FROM ecommerce_sales;
