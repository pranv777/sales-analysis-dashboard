# Power BI Dashboard - Build Guide (about 60-90 minutes)

Open `Sales_Analysis_Dashboard.pbix` for the validated three-page report using the Kaggle data. Use **Home > Refresh** after updating the cleaned CSV. The slicers are synced across the three report pages. Drill-through pages, custom tooltip pages and reset bookmarks below are optional extensions.

The CSV loader renames the row-level `Profit Margin %` column to `Row Profit Margin %`, allowing the weighted `Profit Margin %` measure to use its intended name. If loading from the SQL view instead, make the same rename before creating the measures. Sales and profit retain source precision.

This folder includes the Power Query script, DAX measures and colour theme for rebuilding the report. The [dashboard screenshots](screenshots/) show the finished layout and current results.

![Finished Executive overview](screenshots/01-executive-overview.png)

## Step 1 - Load the data
Refresh Excel Power Query and export the cleaned CSV first, following `excel/EXCEL_CLEANING_STEPS.md`. Refresh SQL and reconcile its KPI output using `sql/README_SQL.md`. Existing CSVs and chart images are saved snapshots.

1. Open **Power BI Desktop** > **Home > Transform data > New Source > Blank Query > Advanced Editor**.
2. Paste `power_query_load.m`, set `FilePath` to your `data/cleaned/superstore_cleaned.csv`, click **Done**.
3. Rename the query to **Sales** > **Close & Apply**.
   *(Prefer SQL? Connect to `vw_sales_detail` from `sql/08_powerbi_views.sql`. It exposes the same 28 display column names as the CSV. SQLite requires a compatible ODBC driver. Refresh the database/views with the SQL driver first.)*

## Step 2 - Model
1. **Modeling > New table** > paste the `Calendar` table from `DAX_measures.dax`.
2. Right-click Calendar > **Mark as date table** > Date column.
3. **Model view:** drag `Calendar[Date]` onto `Sales[Order Date]` (one-to-many, single direction).
4. Sort `Calendar[Month]` by `Calendar[Month Number]`.
5. In Sales add the calculated columns **Discount Band** and **Discount Band Sort**; sort Band by Sort.
6. Create the measures from `DAX_measures.dax` (put them in a `_Measures` table for tidiness).
7. Set formats: Total Sales / Profit / AOV = `$#,0`, Profit Margin % = `0.0%`, Orders / Units = `#,0`.

## Step 3 - Apply the theme
**View > Themes > Browse for themes** > `sales_dashboard_theme.json`.

## Step 4 - Build the pages (canvas 16:9, 1280x720)

### Page 1 - Executive Overview
| Visual | Fields | Notes |
|---|---|---|
| 6 x **Card** (top row) | Total Sales, Total Profit, Profit Margin %, Total Orders, Avg Order Value, Units Sold | Add the `Sales YoY %` / `Profit YoY %` as the card "reference label" or a small text under each card |
| **Line chart** | X: Calendar[Year-Month]; Y: Total Sales, Sales 3M Avg (monthly) | Title "Monthly Sales Trend" |
| **Clustered column** | X: Calendar[Year]; Y: Total Sales, Total Profit | Add data labels |
| **Clustered bar** | Y: Region; X: Total Sales; tooltip: Profit Margin % | |
| **Donut / bar** | Category; Total Sales | |
| **Slicers** (top right) | Calendar[Year], Region, Category, Segment | Use *Dropdown* style |

### Page 2 - Product & Category Performance
| Visual | Fields | Notes |
|---|---|---|
| **Bar chart** (Top 10) | Product Name; Total Profit | Filters pane > Product Name > *Top N* = 10 by Total Profit |
| **Bar chart** (Bottom 10) | Product Name; Total Profit | Filters pane > *Bottom N* = 10 by Total Profit; colour red |
| **Bar chart** | Sub-Category; Total Profit | Conditional colour: Format > Bars > Colors > fx > rules: `< 0` red |
| **Matrix** | Rows: Category > Sub-Category; Values: Total Sales, Total Profit, Profit Margin % | Conditional formatting (data bars on profit, `Margin Color` on margin) |
| **Column chart** | Discount Band; Profit Margin % | Shows how deeper discounts destroy margin |
| **Scatter** | X: Total Sales; Y: Profit Margin %; Details: Sub-Category; Size: Units Sold | Find big-but-unprofitable sub-categories |

### Page 3 - Regions & Time Analysis
| Visual | Fields | Notes |
|---|---|---|
| **Filled map** (or bar chart) | State; Total Profit | Colour scale red > yellow > teal |
| **Clustered column** | Region; Total Sales, Total Profit | |
| **Column chart** - seasonality | X: Calendar[Month]; Y: Seasonality Index | Add a constant line at 1.0 (Analytics pane) |
| **Line chart** | X: Calendar[Month]; Legend: Calendar[Year]; Y: Total Sales | Compare years month by month |
| **Table** | Year, Total Sales, Sales YoY %, Total Profit, Profit YoY % | |
| **Matrix (heatmap)** | Rows: Region; Columns: Category; Values: Profit Margin % | Conditional background colour |

## Step 5 - Make it interactive
* **Sync slicers:** View > Sync slicers - tick all three pages for Year / Region / Category / Segment.
* **Drill-through:** create a hidden page *Product Detail*; drag `Product Name` into *Drill through*; add a table of orders.
* **Tooltips:** Create a tooltip page with a small trend chart; assign it to the region bar chart.
* **Bookmarks:** add "Reset filters" button: Insert > Buttons > Bookmark (save a bookmark with no filters applied).
* **Navigation:** Insert > Buttons > Page navigator.
* **Edit interactions:** Format > Edit interactions so slicers do not filter the KPI trend where you do not want them to.

## Step 6 - Validate before you publish
For each later refresh: finish Excel refresh and CSV export, run the SQL refresh, then choose **Home > Refresh** in Power BI. Verify the selected source/date period, synced slicers and the six KPIs before updating the written report and PNG snapshots in `analysis/`.

KPI cards must match the SQL results (`sql/results/kpi_overall.csv`):

| KPI | Matches SQL column |
|---|---|
| Total Sales | `total_sales` |
| Total Profit | `total_profit` |
| Profit Margin % | `profit_margin_pct` |
| Total Orders | `total_orders` |
| Avg Order Value | `avg_order_value` |
| Units Sold | `total_quantity_sold` |

If you load the **real Kaggle file** the totals should be roughly $2.30M sales, ~$286K profit, ~12.5% margin and about
5,000 orders - note that 'Total Orders' counts *distinct* Order IDs. A mismatch usually means a wrong data type
(dates loaded as text) or a missing relationship to the Calendar table.

## Step 7 - Publish / present
* **File > Save** as `Sales_Analysis_Dashboard.pbix` into this folder.
* **Home > Publish** to Power BI Service (free account is enough to view; sharing needs Pro).
* Export screenshots/PDF for your portfolio: **File > Export > PDF**, and add them to the README.

## Design tips
* Max 6-8 visuals per page; KPIs on the top row, trend in the middle, breakdowns at the bottom.
* One colour for "good", one for "bad" (red) - used consistently.
* Give every visual a clear title and format numbers ($K / $M).
