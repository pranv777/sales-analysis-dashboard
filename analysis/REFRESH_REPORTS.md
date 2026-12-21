# Refresh the written report and chart images

The recommendations and PNGs are saved snapshots. Refresh them manually after Excel cleaning, SQL execution and KPI reconciliation. Build or refresh the Power BI report using `powerbi/POWERBI_BUILD_GUIDE.md`.

The current snapshots use the real Kaggle dataset. The workbook's `Report_Charts` sheet contains native editable charts and their SQL result tables. Regional sales and margin are shown as two aligned charts in one image. To refresh these charts manually, replace their source tables with the corresponding SQL results, retain numeric types, recalculate and save each chart as PNG. For the regional image, combine its two charts in the same layout.

## Report sources

| Report section | SQL result files in `sql/results/` |
|---|---|
| Headline KPIs | `kpi_overall.csv` |
| Growth | `yearly_sales_growth.csv`, `monthly_sales_mom_growth.csv` |
| Seasonality | `seasonality_index_by_month.csv`, `quarter_share_of_annual_sales.csv` |
| Categories/products | `category_performance.csv`, `subcategory_performance.csv`, `loss_making_summary.csv`, top/bottom product files |
| Geography | `region_performance.csv`, `region_x_category_profit.csv`, `state_performance.csv` |
| Discount policy | `discount_impact_on_profit.csv` |
| Customers | `pareto_top20pct_customers.csv`, `top10_customers_by_sales.csv`, `customer_frequency_distribution.csv` |

Update the data source, period and figures in `insights_and_recommendations.md`. CAGR = (last-year sales / first-year sales)^(1 / elapsed years) - 1. Reassess each recommendation against the current results. Describe discount and margin relationships as associations.

## Recreate all seven chart images

Import result CSVs through Excel **Data > From Text/CSV**, or use equivalent Power BI visuals. Preserve each filename so the report's image links remain valid.

| Image in `analysis/charts/` | SQL data | Chart |
|---|---|---|
| `01_yearly_sales_profit.png` | `yearly_sales_growth.csv` | Clustered columns: year, sales and profit |
| `02_monthly_trend.png` | `monthly_sales_mom_growth.csv` | Lines: year-month, sales and moving average |
| `03_seasonality_index.png` | `seasonality_index_by_month.csv` | Columns: month, seasonality index; reference 1.0 |
| `04_subcategory_profit.png` | `subcategory_performance.csv` | Horizontal bars: sub-category, profit; highlight negative values |
| `05_region_sales_margin.png` | `region_performance.csv` | Combo: region sales columns, margin line on secondary axis |
| `06_discount_vs_margin.png` | `discount_impact_on_profit.csv` | Columns: discount band and margin |
| `07_category_sales_profit.png` | `category_performance.csv` | Clustered columns: category, sales and profit |

In Excel, right-click the chart and choose **Save as Picture > PNG**. Preserve a readable title, axes, units and negative-profit colours. Power BI users can copy/export supported visuals and save the images through their normal image workflow. Review all updated charts alongside the written report before presenting.

SQL margin values such as 11.2 are percentage points; divide by 100 before applying Excel's percentage number format. Keep calendar months chronological and discount bands ordered by increasing discount. The seven old images remain historical until you replace them; changing CSVs does not refresh PNGs automatically.
