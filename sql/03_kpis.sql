-- =====================================================================
-- 03_kpis.sql
-- Headline business KPIs. These match the KPI cards on the Power BI dashboard.
--   Profit Margin     = Total Profit / Total Sales
--   Average Order Val = Total Sales  / Number of distinct orders
-- =====================================================================

-- QUERY: kpi_overall
SELECT ROUND(SUM(sales), 2)                                   AS total_sales,
       ROUND(SUM(profit), 2)                                  AS total_profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2)             AS profit_margin_pct,
       SUM(quantity)                                          AS total_quantity_sold,
       COUNT(DISTINCT order_id)                               AS total_orders,
       COUNT(DISTINCT customer_id)                            AS total_customers,
       ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2)        AS avg_order_value,
       ROUND(SUM(quantity) * 1.0 / COUNT(DISTINCT order_id), 2) AS avg_units_per_order,
       ROUND(AVG(discount) * 100, 2)                          AS avg_discount_pct
FROM superstore_sales;

-- QUERY: kpi_by_year
SELECT order_year,
       ROUND(SUM(sales), 2)                           AS total_sales,
       ROUND(SUM(profit), 2)                          AS total_profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2)     AS profit_margin_pct,
       SUM(quantity)                                  AS units_sold,
       COUNT(DISTINCT order_id)                       AS orders,
       ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM superstore_sales
GROUP BY order_year
ORDER BY order_year;

-- QUERY: kpi_by_segment
SELECT segment,
       ROUND(SUM(sales), 2)                           AS total_sales,
       ROUND(SUM(profit), 2)                          AS total_profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2)     AS profit_margin_pct,
       COUNT(DISTINCT order_id)                       AS orders,
       COUNT(DISTINCT customer_id)                    AS customers,
       ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM superstore_sales
GROUP BY segment
ORDER BY total_sales DESC;

-- QUERY: kpi_by_ship_mode
SELECT ship_mode,
       COUNT(DISTINCT order_id)             AS orders,
       ROUND(AVG(delivery_days), 2)         AS avg_delivery_days,
       ROUND(SUM(sales), 2)                 AS total_sales,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY ship_mode
ORDER BY orders DESC;
