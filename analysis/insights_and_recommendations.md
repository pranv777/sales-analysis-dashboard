# Business Insights and Recommendations

Source: the downloaded [Kaggle Superstore dataset](https://www.kaggle.com/datasets/vivek468/superstore-dataset-final), `data/raw/Sample - Superstore.csv`. Refreshed on 15 December 2026. Period: **3 January 2014–30 December 2017**. These findings use the Kaggle sample transactions, replacing the former synthetic-data examples.

## Headline KPIs

| KPI | Value |
|---|---|
| Sales | $2,297,200.86 |
| Profit | $286,397.02 |
| Weighted profit margin | 12.47% |
| Distinct orders | 5,009 |
| Average order value | $458.61 |
| Units sold | 37,873 |
| Customers | 793 |
| Average line-item discount | 15.62% |

Source: `sql/results/kpi_overall.csv`. Sales and profit retain source precision throughout cleaning and aggregation. Displayed totals are rounded only at the reporting stage.

## Growth

Sales rose from **$484,247.50 in 2014** to **$733,215.26 in 2017**, a CAGR of approximately **14.8%** across three annual intervals. Growth was uneven: sales declined **2.83% in 2015**, then grew **29.47% in 2016** and **20.36% in 2017**.

Profit grew **14.24% in 2017**, slower than sales. Annual margin slipped from **13.43% to 12.74%**, so revenue growth did not translate into an equal rate of profit growth. Review product mix, discounting and region/category profitability before attributing the change to operating efficiency.

Sources: `yearly_sales_growth.csv`, `kpi_by_year.csv`.

![Annual sales and profit](charts/01_yearly_sales_profit.png)
![Monthly sales](charts/02_monthly_trend.png)

## Seasonality

**November (1.84×), December (1.70×) and September (1.61×)** have the highest seasonality indices. **February (0.31×)** and **January (0.50×)** are weakest. Q4 accounts for approximately **38.2%** of sales across all years, calculated from the sum of Q4 sales divided by total sales.

Plan inventory and staffing ahead of September and the year-end peak. Compare the same month across years when assessing growth, rather than interpreting every month-to-month change as a sustained trend.

Sources: `seasonality_index_by_month.csv`, `quarter_share_of_annual_sales.csv`.

![Seasonality](charts/03_seasonality_index.png)

## Categories and products

**Technology** leads both revenue (**$836,154.03**, 36.4% of total) and profit (**$145,454.95**), at a **17.40%** margin. **Office Supplies** earns a similar **17.04%** margin. **Furniture** generates **$741,999.80** in sales but only **$18,451.27** in profit, a **2.49%** margin.

The most profitable sub-categories are **Copiers ($55,617.82)**, **Phones ($44,515.73)** and **Accessories ($41,936.64)**. Loss-making sub-categories are **Tables (−$17,725.48)**, **Bookcases (−$3,472.56)** and **Supplies (−$1,189.10)**. Machines have a positive, but thin, **1.79%** margin; they should not be described as a loss-making sub-category.

**302 of 1,862 products (16.2%)** have negative total profit, with combined losses of **$76,721.13**. The strongest individual product is **Canon imageCLASS 2200 Advanced Copier ($25,199.93 profit)**. The weakest is **Cubify CubeX 3D Printer Double Head Print (−$8,879.97)**.

Review price, discount and supplier economics for Tables and Bookcases. Protect availability of profitable products, while checking whether concentrated high-value orders make a product's results unusually volatile.

Sources: `category_performance.csv`, `subcategory_performance.csv`, `loss_making_summary.csv`, `top10_products_by_profit.csv`, `bottom10_products_by_profit.csv`.

![Sub-category profitability](charts/04_subcategory_profit.png)
![Category sales and profit](charts/07_category_sales_profit.png)

## Regions

**West** leads sales (**$725,457.82**), profit (**$108,418.45**) and regional margin (**14.94%**). **Central** has the weakest regional margin (**7.92%**) on **$501,239.89** in sales and the highest average line-item discount (**24.0%**). Central is profitable overall; the former near-zero-margin synthetic example no longer applies.

**Central Furniture loses $2,871.05**, at a **−1.75%** margin. Prioritize this region/category combination for a pricing and promotion review, then monitor whether changes improve profit without an unacceptable loss in demand.

Sources: `region_performance.csv`, `region_x_category_profit.csv`.

![Regional sales and margin](charts/05_region_sales_margin.png)

## Discounts

| Discount band | Sales | Profit | Margin |
|---|---:|---:|---:|
| No discount | $1,087,908.47 | $320,987.60 | 29.51% |
| 1–20% | $846,522.24 | $100,785.47 | 11.91% |
| 21–40% | $234,137.90 | −$35,817.47 | −15.30% |
| Over 40% | $128,632.25 | −$99,558.59 | −77.40% |

Deep discounts are associated with negative margins. Test tighter approval rules above 20%, evaluate the affected products and regions separately, and track contribution to profit. This observational comparison does **not** establish that discounts alone caused the losses: category mix and other differences may contribute.

Source: `discount_impact_on_profit.csv`.

![Discounts and margin](charts/06_discount_vs_margin.png)

## Customers

The top 20% of customers account for approximately **48% of sales**. This is meaningful concentration, but it is not an 80/20 pattern. Use targeted account management and retention tests for high-value customers, while evaluating profit as well as revenue.

Source: `pareto_top20pct_customers.csv`. The SQL selects the highest-spending whole number of customers up to the 20% threshold.

## Recommended actions

1. Review deep-discount policies, starting with the two bands above 20% that lose money in aggregate.
2. Investigate Furniture, especially Tables and Bookcases and the Central region.
3. Monitor the decline in annual margin from 2016 to 2017 alongside sales growth.
4. Prepare stock and staffing for September, November and December.
5. Protect profitable Technology products and test retention offers for high-value customers.
6. Review the dashboard monthly, comparing both dollars and weighted margins and checking filters before drawing conclusions.

## Quality checks and limitations

All **9,994** source rows were retained. Cleaning normalized whitespace in **48 cells**. No exact duplicate rows, missing required dates/numbers, non-positive sales/quantities, invalid discount ranges, or ship-before-order dates were found. Repeated order/product pairs in the quality report are not exact duplicate rows and were retained.

The original file is Windows-1252. `data/raw/superstore_import_utf8.csv` is an encoding-only copy for SQLite imports. Postal codes remain text. A product's summed profit and an order's distinct count use their respective identifiers.

The data does not separately identify marketing spend, product cost drivers, returns or causal promotion effects. The Kaggle sample supports a portfolio analysis, not audited claims about a currently operating retailer. The workbook, PNGs and written report are refreshed snapshots; later source changes require the documented refresh workflow.
