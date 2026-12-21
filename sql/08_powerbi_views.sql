-- =====================================================================
-- 08_powerbi_views.sql
-- Ready-made views you can connect Power BI to instead of the raw table.
-- =====================================================================

DROP VIEW IF EXISTS vw_sales_detail;
CREATE VIEW vw_sales_detail AS
SELECT row_id AS "Row ID", order_id AS "Order ID", order_date AS "Order Date",
       ship_date AS "Ship Date", ship_mode AS "Ship Mode", customer_id AS "Customer ID",
       customer_name AS "Customer Name", segment AS "Segment", country AS "Country",
       city AS "City", state AS "State", postal_code AS "Postal Code", region AS "Region",
       product_id AS "Product ID", category AS "Category", sub_category AS "Sub-Category",
       product_name AS "Product Name", sales AS "Sales", quantity AS "Quantity",
       discount AS "Discount", profit AS "Profit", order_year AS "Order Year",
       order_month AS "Order Month", month_name AS "Month Name", order_quarter AS "Order Quarter",
       year_month AS "Year-Month", delivery_days AS "Delivery Days", profit_margin AS "Profit Margin %"
FROM superstore_sales;

DROP VIEW IF EXISTS vw_monthly_summary;
CREATE VIEW vw_monthly_summary AS
SELECT year_month, order_year, order_month,
       SUM(sales) AS sales, SUM(profit) AS profit, SUM(quantity) AS quantity,
       COUNT(DISTINCT order_id) AS orders
FROM superstore_sales
GROUP BY year_month, order_year, order_month;

DROP VIEW IF EXISTS vw_product_summary;
CREATE VIEW vw_product_summary AS
SELECT product_id, product_name, category, sub_category,
       SUM(sales) AS sales, SUM(profit) AS profit, SUM(quantity) AS quantity,
       AVG(discount) AS avg_discount
FROM superstore_sales
GROUP BY product_id, product_name, category, sub_category;

DROP VIEW IF EXISTS vw_region_summary;
CREATE VIEW vw_region_summary AS
SELECT region, state,
       SUM(sales) AS sales, SUM(profit) AS profit, COUNT(DISTINCT order_id) AS orders
FROM superstore_sales
GROUP BY region, state;
