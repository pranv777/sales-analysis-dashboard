-- Run in SQLite CLI from project root: .read sql/run_pipeline.sql
-- Refreshes the sales table and overwrites named result CSVs.
-- Keep SELECT blocks synchronized with analytical SQL files 02 through 07.
.bail on
BEGIN IMMEDIATE;
.read sql/01_create_tables.sql
.mode csv
.import --skip 1 data/cleaned/superstore_cleaned.csv superstore_sales
.read sql/08_powerbi_views.sql
COMMIT;
.headers on
.mode csv

-- QUERY: dq_row_count_and_date_range
.once sql/results/dq_row_count_and_date_range.csv
SELECT COUNT(*)                    AS total_rows,
       COUNT(DISTINCT order_id)    AS distinct_orders,
       COUNT(DISTINCT customer_id) AS distinct_customers,
       COUNT(DISTINCT product_id)  AS distinct_products,
       MIN(order_date)             AS first_order_date,
       MAX(order_date)             AS last_order_date
FROM superstore_sales;

-- QUERY: dq_null_checks
.once sql/results/dq_null_checks.csv
SELECT SUM(CASE WHEN order_date  IS NULL THEN 1 ELSE 0 END) AS null_order_date,
       SUM(CASE WHEN sales       IS NULL THEN 1 ELSE 0 END) AS null_sales,
       SUM(CASE WHEN profit      IS NULL THEN 1 ELSE 0 END) AS null_profit,
       SUM(CASE WHEN region      IS NULL THEN 1 ELSE 0 END) AS null_region,
       SUM(CASE WHEN postal_code = 'Unknown' THEN 1 ELSE 0 END) AS unknown_postal_code
FROM superstore_sales;

-- QUERY: dq_business_rule_violations
.once sql/results/dq_business_rule_violations.csv
SELECT SUM(CASE WHEN ship_date < order_date THEN 1 ELSE 0 END) AS ship_before_order,
       SUM(CASE WHEN sales <= 0             THEN 1 ELSE 0 END) AS non_positive_sales,
       SUM(CASE WHEN quantity <= 0          THEN 1 ELSE 0 END) AS non_positive_quantity,
       SUM(CASE WHEN discount < 0 OR discount > 1 THEN 1 ELSE 0 END) AS invalid_discount
FROM superstore_sales;

-- QUERY: dq_duplicate_line_items
.once sql/results/dq_duplicate_line_items.csv
SELECT order_id, product_id, COUNT(*) AS times_seen
FROM superstore_sales
GROUP BY order_id, product_id
HAVING COUNT(*) > 1
ORDER BY times_seen DESC
LIMIT 20;

-- QUERY: dq_distinct_dimension_values
.once sql/results/dq_distinct_dimension_values.csv
SELECT 'region' AS dimension, region AS value, COUNT(*) AS rows_count FROM superstore_sales GROUP BY region
UNION ALL
SELECT 'category', category, COUNT(*) FROM superstore_sales GROUP BY category
UNION ALL
SELECT 'segment', segment, COUNT(*) FROM superstore_sales GROUP BY segment
UNION ALL
SELECT 'ship_mode', ship_mode, COUNT(*) FROM superstore_sales GROUP BY ship_mode;

-- QUERY: kpi_overall
.once sql/results/kpi_overall.csv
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
.once sql/results/kpi_by_year.csv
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
.once sql/results/kpi_by_segment.csv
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
.once sql/results/kpi_by_ship_mode.csv
SELECT ship_mode,
       COUNT(DISTINCT order_id)             AS orders,
       ROUND(AVG(delivery_days), 2)         AS avg_delivery_days,
       ROUND(SUM(sales), 2)                 AS total_sales,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY ship_mode
ORDER BY orders DESC;

-- QUERY: yearly_sales_growth
.once sql/results/yearly_sales_growth.csv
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
.once sql/results/quarterly_sales.csv
SELECT order_year,
       order_quarter,
       ROUND(SUM(sales), 2)  AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit,
       COUNT(DISTINCT order_id) AS orders
FROM superstore_sales
GROUP BY order_year, order_quarter
ORDER BY order_year, order_quarter;

-- QUERY: monthly_sales_mom_growth
.once sql/results/monthly_sales_mom_growth.csv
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
.once sql/results/same_month_yoy_growth.csv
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
.once sql/results/best_and_worst_months.csv
SELECT * FROM (SELECT 'Best 5 months' AS ranking, year_month,
                      ROUND(SUM(sales), 2) AS total_sales, ROUND(SUM(profit), 2) AS total_profit
               FROM superstore_sales GROUP BY year_month ORDER BY SUM(sales) DESC LIMIT 5)
UNION ALL
SELECT * FROM (SELECT 'Worst 5 months', year_month,
                      ROUND(SUM(sales), 2), ROUND(SUM(profit), 2)
               FROM superstore_sales GROUP BY year_month ORDER BY SUM(sales) ASC LIMIT 5);

-- QUERY: category_performance
.once sql/results/category_performance.csv
SELECT category,
       ROUND(SUM(sales), 2)                       AS total_sales,
       ROUND(SUM(profit), 2)                      AS total_profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS profit_margin_pct,
       SUM(quantity)                              AS units_sold,
       ROUND(100.0 * SUM(sales) / (SELECT SUM(sales) FROM superstore_sales), 2) AS pct_of_total_sales
FROM superstore_sales
GROUP BY category
ORDER BY total_profit DESC;

-- QUERY: subcategory_performance
.once sql/results/subcategory_performance.csv
SELECT category,
       sub_category,
       ROUND(SUM(sales), 2)                       AS total_sales,
       ROUND(SUM(profit), 2)                      AS total_profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS profit_margin_pct,
       SUM(quantity)                              AS units_sold,
       ROUND(AVG(discount) * 100, 1)              AS avg_discount_pct,
       RANK() OVER (ORDER BY SUM(profit) DESC)    AS profit_rank
FROM superstore_sales
GROUP BY category, sub_category
ORDER BY total_profit DESC;

-- QUERY: top10_products_by_sales
.once sql/results/top10_products_by_sales.csv
SELECT product_name, category, sub_category,
       ROUND(SUM(sales), 2)  AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit,
       SUM(quantity)         AS units_sold
FROM superstore_sales
GROUP BY product_id, product_name, category, sub_category
ORDER BY total_sales DESC
LIMIT 10;

-- QUERY: top10_products_by_profit
.once sql/results/top10_products_by_profit.csv
SELECT product_name, category, sub_category,
       ROUND(SUM(profit), 2) AS total_profit,
       ROUND(SUM(sales), 2)  AS total_sales,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY product_id, product_name, category, sub_category
ORDER BY total_profit DESC
LIMIT 10;

-- QUERY: bottom10_products_by_profit
.once sql/results/bottom10_products_by_profit.csv
SELECT product_name, category, sub_category,
       ROUND(SUM(profit), 2) AS total_profit,
       ROUND(SUM(sales), 2)  AS total_sales,
       ROUND(AVG(discount) * 100, 1) AS avg_discount_pct
FROM superstore_sales
GROUP BY product_id, product_name, category, sub_category
ORDER BY total_profit ASC
LIMIT 10;

-- QUERY: loss_making_summary
.once sql/results/loss_making_summary.csv
-- How much money is lost by unprofitable products, and how big a share of products is that?
WITH product_profit AS (
    SELECT product_id, SUM(sales) AS sales, SUM(profit) AS profit
    FROM superstore_sales
    GROUP BY product_id
)
SELECT COUNT(*)                                                 AS total_products,
       SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END)              AS loss_making_products,
       ROUND(100.0 * SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_products_losing_money,
       ROUND(SUM(CASE WHEN profit < 0 THEN profit ELSE 0 END), 2) AS total_losses,
       ROUND(SUM(CASE WHEN profit >= 0 THEN profit ELSE 0 END), 2) AS total_gains
FROM product_profit;

-- QUERY: region_performance
.once sql/results/region_performance.csv
SELECT region,
       ROUND(SUM(sales), 2)                       AS total_sales,
       ROUND(SUM(profit), 2)                      AS total_profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS profit_margin_pct,
       COUNT(DISTINCT order_id)                   AS orders,
       COUNT(DISTINCT customer_id)                AS customers,
       ROUND(AVG(discount) * 100, 1)              AS avg_discount_pct
FROM superstore_sales
GROUP BY region
ORDER BY total_profit DESC;

-- QUERY: state_performance
.once sql/results/state_performance.csv
SELECT region, state,
       ROUND(SUM(sales), 2)                       AS total_sales,
       ROUND(SUM(profit), 2)                      AS total_profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY region, state
ORDER BY total_profit DESC;

-- QUERY: region_x_category_profit
.once sql/results/region_x_category_profit.csv
SELECT region, category,
       ROUND(SUM(sales), 2)                       AS total_sales,
       ROUND(SUM(profit), 2)                      AS total_profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY region, category
ORDER BY region, total_profit DESC;

-- QUERY: discount_impact_on_profit
.once sql/results/discount_impact_on_profit.csv
-- Does deeper discounting destroy profit?
SELECT CASE WHEN discount = 0    THEN '0% (no discount)'
            WHEN discount <= 0.2 THEN '1-20%'
            WHEN discount <= 0.4 THEN '21-40%'
            ELSE                      'Over 40%' END AS discount_band,
       COUNT(*)                                       AS line_items,
       ROUND(SUM(sales), 2)                           AS total_sales,
       ROUND(SUM(profit), 2)                          AS total_profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2)     AS profit_margin_pct
FROM superstore_sales
GROUP BY 1
ORDER BY MIN(discount);

-- QUERY: top3_subcategories_per_region
.once sql/results/top3_subcategories_per_region.csv
WITH ranked AS (
    SELECT region, sub_category,
           SUM(profit) AS profit,
           ROW_NUMBER() OVER (PARTITION BY region ORDER BY SUM(profit) DESC) AS rn
    FROM superstore_sales
    GROUP BY region, sub_category
)
SELECT region, sub_category, ROUND(profit, 2) AS total_profit, rn AS rank_in_region
FROM ranked
WHERE rn <= 3
ORDER BY region, rn;

-- QUERY: seasonality_index_by_month
.once sql/results/seasonality_index_by_month.csv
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
.once sql/results/quarter_share_of_annual_sales.csv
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
.once sql/results/category_sales_by_month_of_year.csv
SELECT order_month, month_name, category,
       ROUND(SUM(sales), 2)  AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit
FROM superstore_sales
GROUP BY order_month, month_name, category
ORDER BY order_month, category;

-- QUERY: orders_by_day_of_week
.once sql/results/orders_by_day_of_week.csv
-- strftime('%w') -> 0 = Sunday ... 6 = Saturday (SQLite).  MySQL: DAYOFWEEK(); PostgreSQL: EXTRACT(DOW ...)
SELECT CASE strftime('%w', order_date)
            WHEN '0' THEN '7-Sun' WHEN '1' THEN '1-Mon' WHEN '2' THEN '2-Tue' WHEN '3' THEN '3-Wed'
            WHEN '4' THEN '4-Thu' WHEN '5' THEN '5-Fri' ELSE '6-Sat' END AS day_of_week,
       COUNT(DISTINCT order_id)  AS orders,
       ROUND(SUM(sales), 2)      AS total_sales
FROM superstore_sales
GROUP BY 1
ORDER BY 1;

-- QUERY: top10_customers_by_sales
.once sql/results/top10_customers_by_sales.csv
SELECT customer_id, customer_name, segment,
       COUNT(DISTINCT order_id)   AS orders,
       ROUND(SUM(sales), 2)       AS total_sales,
       ROUND(SUM(profit), 2)      AS total_profit
FROM superstore_sales
GROUP BY customer_id, customer_name, segment
ORDER BY total_sales DESC
LIMIT 10;

-- QUERY: customer_frequency_distribution
.once sql/results/customer_frequency_distribution.csv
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
.once sql/results/pareto_top20pct_customers.csv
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

.output stdout
.print Finished. Review sql/results/dq_*.csv and reconcile kpi_overall.csv with Excel.
