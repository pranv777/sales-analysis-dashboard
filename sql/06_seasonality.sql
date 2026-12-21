-- =====================================================================
-- 06_seasonality.sql
-- Seasonal patterns. Seasonality Index = month's average sales / average of all monthly averages.
--   Index > 1.00  -> stronger than a typical month        Index < 1.00 -> weaker
-- =====================================================================

-- QUERY: seasonality_index_by_month
WITH month_totals AS (
    SELECT order_year, order_month, month_name, SUM(sales) AS sales, SUM(profit) AS profit
    FROM superstore_sales
    GROUP BY order_year, order_month, month_name
),
month_avg AS (
    SELECT order_month, month_name,
           AVG(sales)  AS avg_sales,
           AVG(profit) AS avg_profit
    FROM month_totals
    GROUP BY order_month, month_name
)
SELECT order_month,
       month_name,
       ROUND(avg_sales, 2)  AS avg_monthly_sales,
       ROUND(avg_profit, 2) AS avg_monthly_profit,
       ROUND(avg_sales / (SELECT AVG(avg_sales) FROM month_avg), 3) AS seasonality_index
FROM month_avg
ORDER BY order_month;

-- QUERY: quarter_share_of_annual_sales
WITH q AS (
    SELECT order_year, order_quarter, SUM(sales) AS sales
    FROM superstore_sales GROUP BY order_year, order_quarter
)
SELECT order_year, order_quarter,
       ROUND(sales, 2) AS total_sales,
       ROUND(100.0 * sales / SUM(sales) OVER (PARTITION BY order_year), 1) AS pct_of_year
FROM q
ORDER BY order_year, order_quarter;

-- QUERY: category_sales_by_month_of_year
SELECT order_month, month_name, category,
       ROUND(SUM(sales), 2)  AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit
FROM superstore_sales
GROUP BY order_month, month_name, category
ORDER BY order_month, category;

-- QUERY: orders_by_day_of_week
-- strftime('%w') -> 0 = Sunday ... 6 = Saturday (SQLite).  MySQL: DAYOFWEEK(); PostgreSQL: EXTRACT(DOW ...)
SELECT CASE strftime('%w', order_date)
            WHEN '0' THEN '7-Sun' WHEN '1' THEN '1-Mon' WHEN '2' THEN '2-Tue' WHEN '3' THEN '3-Wed'
            WHEN '4' THEN '4-Thu' WHEN '5' THEN '5-Fri' ELSE '6-Sat' END AS day_of_week,
       COUNT(DISTINCT order_id)  AS orders,
       ROUND(SUM(sales), 2)      AS total_sales
FROM superstore_sales
GROUP BY 1
ORDER BY 1;
