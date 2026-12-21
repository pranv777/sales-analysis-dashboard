-- =====================================================================
-- 07_customer_segment_analysis.sql   (bonus analysis)
-- =====================================================================

-- QUERY: top10_customers_by_sales
SELECT customer_id, customer_name, segment,
       COUNT(DISTINCT order_id)   AS orders,
       ROUND(SUM(sales), 2)       AS total_sales,
       ROUND(SUM(profit), 2)      AS total_profit
FROM superstore_sales
GROUP BY customer_id, customer_name, segment
ORDER BY total_sales DESC
LIMIT 10;

-- QUERY: customer_frequency_distribution
WITH cust AS (
    SELECT customer_id, COUNT(DISTINCT order_id) AS orders
    FROM superstore_sales GROUP BY customer_id
)
SELECT CASE WHEN orders = 1 THEN '1 order'
            WHEN orders BETWEEN 2 AND 4 THEN '2-4 orders'
            WHEN orders BETWEEN 5 AND 8 THEN '5-8 orders'
            ELSE '9+ orders' END AS order_frequency,
       COUNT(*) AS customers
FROM cust
GROUP BY 1
ORDER BY MIN(orders);

-- QUERY: pareto_top20pct_customers
-- Do the top 20% of customers drive ~80% of revenue?
WITH cust AS (
    SELECT customer_id, SUM(sales) AS sales FROM superstore_sales GROUP BY customer_id
),
ranked AS (
    SELECT customer_id, sales,
           ROW_NUMBER() OVER (ORDER BY sales DESC) AS rn,
           COUNT(*) OVER () AS n
    FROM cust
)
SELECT ROUND(100.0 * SUM(CASE WHEN rn <= 0.2 * n THEN sales ELSE 0 END) / SUM(sales), 1) AS pct_sales_from_top20pct_customers
FROM ranked;
