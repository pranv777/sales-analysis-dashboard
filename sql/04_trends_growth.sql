-- =====================================================================
-- 04_trends_growth.sql
-- Time-series analysis: yearly, quarterly and monthly trends plus growth rates.
-- Uses window functions (LAG, SUM OVER, AVG OVER) - supported by SQLite 3.25+,
-- MySQL 8+, PostgreSQL and SQL Server.
-- =====================================================================

-- QUERY: yearly_sales_growth
WITH yearly AS (
    SELECT order_year,
           SUM(sales)  AS sales,
           SUM(profit) AS profit
    FROM superstore_sales
    GROUP BY order_year
)
SELECT order_year,
       ROUND(sales, 2)  AS total_sales,
       ROUND(profit, 2) AS total_profit,
       ROUND(100.0 * (sales  - LAG(sales)  OVER (ORDER BY order_year)) / LAG(sales)  OVER (ORDER BY order_year), 2) AS sales_yoy_growth_pct,
       ROUND(100.0 * (profit - LAG(profit) OVER (ORDER BY order_year)) / LAG(profit) OVER (ORDER BY order_year), 2) AS profit_yoy_growth_pct
FROM yearly
ORDER BY order_year;

-- QUERY: quarterly_sales
SELECT order_year,
       order_quarter,
       ROUND(SUM(sales), 2)  AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit,
       COUNT(DISTINCT order_id) AS orders
FROM superstore_sales
GROUP BY order_year, order_quarter
ORDER BY order_year, order_quarter;

-- QUERY: monthly_sales_mom_growth
WITH monthly AS (
    SELECT year_month,
           SUM(sales)  AS sales,
           SUM(profit) AS profit,
           COUNT(DISTINCT order_id) AS orders
    FROM superstore_sales
    GROUP BY year_month
)
SELECT year_month,
       ROUND(sales, 2)  AS total_sales,
       ROUND(profit, 2) AS total_profit,
       orders,
       ROUND(100.0 * (sales - LAG(sales) OVER (ORDER BY year_month)) / LAG(sales) OVER (ORDER BY year_month), 2) AS sales_mom_growth_pct,
       ROUND(AVG(sales) OVER (ORDER BY year_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS sales_3m_moving_avg,
       ROUND(SUM(sales) OVER (ORDER BY year_month), 2) AS cumulative_sales
FROM monthly
ORDER BY year_month;

-- QUERY: same_month_yoy_growth
-- Compares each month to the SAME month one year earlier (removes seasonality from the comparison).
WITH monthly AS (
    SELECT order_year, order_month, SUM(sales) AS sales
    FROM superstore_sales
    GROUP BY order_year, order_month
)
SELECT order_year,
       order_month,
       ROUND(sales, 2) AS total_sales,
       ROUND(LAG(sales, 1) OVER (PARTITION BY order_month ORDER BY order_year), 2) AS same_month_last_year,
       ROUND(100.0 * (sales - LAG(sales, 1) OVER (PARTITION BY order_month ORDER BY order_year))
             / LAG(sales, 1) OVER (PARTITION BY order_month ORDER BY order_year), 2) AS yoy_growth_pct
FROM monthly
ORDER BY order_year, order_month;

-- QUERY: best_and_worst_months
SELECT * FROM (SELECT 'Best 5 months' AS ranking, year_month,
                      ROUND(SUM(sales), 2) AS total_sales, ROUND(SUM(profit), 2) AS total_profit
               FROM superstore_sales GROUP BY year_month ORDER BY SUM(sales) DESC LIMIT 5)
UNION ALL
SELECT * FROM (SELECT 'Worst 5 months', year_month,
                      ROUND(SUM(sales), 2), ROUND(SUM(profit), 2)
               FROM superstore_sales GROUP BY year_month ORDER BY SUM(sales) ASC LIMIT 5);
