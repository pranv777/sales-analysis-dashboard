-- =====================================================================
-- 05_product_category_region.sql
-- Who is winning and who is losing? Products, categories, sub-categories, regions.
-- =====================================================================

-- QUERY: category_performance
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
SELECT product_name, category, sub_category,
       ROUND(SUM(sales), 2)  AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit,
       SUM(quantity)         AS units_sold
FROM superstore_sales
GROUP BY product_id, product_name, category, sub_category
ORDER BY total_sales DESC
LIMIT 10;

-- QUERY: top10_products_by_profit
SELECT product_name, category, sub_category,
       ROUND(SUM(profit), 2) AS total_profit,
       ROUND(SUM(sales), 2)  AS total_sales,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY product_id, product_name, category, sub_category
ORDER BY total_profit DESC
LIMIT 10;

-- QUERY: bottom10_products_by_profit
SELECT product_name, category, sub_category,
       ROUND(SUM(profit), 2) AS total_profit,
       ROUND(SUM(sales), 2)  AS total_sales,
       ROUND(AVG(discount) * 100, 1) AS avg_discount_pct
FROM superstore_sales
GROUP BY product_id, product_name, category, sub_category
ORDER BY total_profit ASC
LIMIT 10;

-- QUERY: loss_making_summary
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
SELECT region, state,
       ROUND(SUM(sales), 2)                       AS total_sales,
       ROUND(SUM(profit), 2)                      AS total_profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY region, state
ORDER BY total_profit DESC;

-- QUERY: region_x_category_profit
SELECT region, category,
       ROUND(SUM(sales), 2)                       AS total_sales,
       ROUND(SUM(profit), 2)                      AS total_profit,
       ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY region, category
ORDER BY region, total_profit DESC;

-- QUERY: discount_impact_on_profit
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
