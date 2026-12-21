-- =====================================================================
-- 02_data_quality_checks.sql
-- Sanity checks to run right after loading. Every query should return
-- 0 problems (or an explainable number).
-- =====================================================================

-- QUERY: dq_row_count_and_date_range
SELECT COUNT(*)                    AS total_rows,
       COUNT(DISTINCT order_id)    AS distinct_orders,
       COUNT(DISTINCT customer_id) AS distinct_customers,
       COUNT(DISTINCT product_id)  AS distinct_products,
       MIN(order_date)             AS first_order_date,
       MAX(order_date)             AS last_order_date
FROM superstore_sales;

-- QUERY: dq_null_checks
SELECT SUM(CASE WHEN order_date  IS NULL THEN 1 ELSE 0 END) AS null_order_date,
       SUM(CASE WHEN sales       IS NULL THEN 1 ELSE 0 END) AS null_sales,
       SUM(CASE WHEN profit      IS NULL THEN 1 ELSE 0 END) AS null_profit,
       SUM(CASE WHEN region      IS NULL THEN 1 ELSE 0 END) AS null_region,
       SUM(CASE WHEN postal_code = 'Unknown' THEN 1 ELSE 0 END) AS unknown_postal_code
FROM superstore_sales;

-- QUERY: dq_business_rule_violations
SELECT SUM(CASE WHEN ship_date < order_date THEN 1 ELSE 0 END) AS ship_before_order,
       SUM(CASE WHEN sales <= 0             THEN 1 ELSE 0 END) AS non_positive_sales,
       SUM(CASE WHEN quantity <= 0          THEN 1 ELSE 0 END) AS non_positive_quantity,
       SUM(CASE WHEN discount < 0 OR discount > 1 THEN 1 ELSE 0 END) AS invalid_discount
FROM superstore_sales;

-- QUERY: dq_duplicate_line_items
SELECT order_id, product_id, COUNT(*) AS times_seen
FROM superstore_sales
GROUP BY order_id, product_id
HAVING COUNT(*) > 1
ORDER BY times_seen DESC
LIMIT 20;

-- QUERY: dq_distinct_dimension_values
SELECT 'region' AS dimension, region AS value, COUNT(*) AS rows_count FROM superstore_sales GROUP BY region
UNION ALL
SELECT 'category', category, COUNT(*) FROM superstore_sales GROUP BY category
UNION ALL
SELECT 'segment', segment, COUNT(*) FROM superstore_sales GROUP BY segment
UNION ALL
SELECT 'ship_mode', ship_mode, COUNT(*) FROM superstore_sales GROUP BY ship_mode;
