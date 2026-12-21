# Sales Analysis Dashboard — Excel, SQL and Power BI

Retail sales and profitability analysis using the downloaded **Kaggle Superstore dataset**. The stack is **Excel, SQLite SQL and Power BI**, including their native Power Query M and DAX features.

## Current results

The project has been refreshed from `data/raw/Sample - Superstore.csv`, covering **2014–2017**:

| Sales | Profit | Margin | Orders | Units | Customers |
|---:|---:|---:|---:|---:|---:|
| $2,297,200.86 | $286,397.02 | 12.47% | 5,009 | 37,873 | 793 |

Source data comes from the [Kaggle Superstore sample](https://www.kaggle.com/datasets/vivek468/superstore-dataset-final).

## Open the deliverables

- **Power BI:** [Sales_Analysis_Dashboard.pbix](powerbi/Sales_Analysis_Dashboard.pbix), created and saved in Power BI Desktop. It contains Executive overview, Products and categories, and Regions and time pages, with synced Year/Region/Category/Segment slicers and native visuals/tooltips.
- **Excel:** [Superstore_Cleaned_and_Summary.xlsx](excel/Superstore_Cleaned_and_Summary.xlsx), refreshed with real transactions, helper formulas, summary KPIs, the cleaning audit and native charts. `Report_Charts` supplies the report visuals.
- **SQL:** `data/sales.db` and 32 exported analyses in `sql/results/`.
- **Findings:** [Business insights and recommendations](analysis/insights_and_recommendations.md), with seven refreshed chart images.

The workbook, images and written recommendations are snapshots. The Power BI report refreshes from the cleaned CSV. The provided Excel Power Query scripts support future cleaning refreshes, but are not embedded as workbook connections.

## Power BI dashboard preview

![Executive overview of the Superstore dashboard](powerbi/screenshots/01-executive-overview.png)

- [Products and categories](powerbi/screenshots/02-products-and-categories.png)
- [Regions and time](powerbi/screenshots/03-regions-and-time.png)

## Features

Cleaning covers whitespace/casing, dates and numeric types, duplicates, missing values, quality counts and date/delivery/margin helpers. SQL covers KPIs, YoY/MoM growth, moving averages, cumulative sales, seasonality, product/category/region/state performance, discount impact, customer frequency and Pareto concentration. Excel retains formulas and charts; Power BI provides interactive analysis of the same data.

Profit margin = total profit / total sales. Orders count distinct Order IDs. AOV = sales / distinct orders. Preserve source precision and round displays only. SQL margins use percentage points; Excel and DAX margins use fractions formatted as percentages.

## Refresh later

**Excel cleaning route:** Follow [the Excel guide](excel/EXCEL_CLEANING_STEPS.md), export the cleaned CSV and audit, then run `sql/run_pipeline.sql` in the SQLite client from the project root.

**SQL cleaning route:** The supplied `data/raw/superstore_import_utf8.csv` is an encoding-only copy of the Kaggle file. When replacing the source, recreate that copy using Excel's CSV UTF-8 export while preserving US date text and decimal points. Then start `sqlite3 data/sales.db` from the project root and enter `.read sql/run_from_raw.sql`. This cleans the raw data, refreshes the shared cleaned CSV/audit, and executes every analysis. See [SQL instructions](sql/README_SQL.md).

Finally refresh Power BI, update Excel source rows and formula ranges or connect the provided Power Query, and manually revise the recommendations and PNGs using [the reporting guide](analysis/REFRESH_REPORTS.md). Reconcile the six core KPIs with `sql/results/kpi_overall.csv`.

## Useful findings

- Sales grew 20.36% in 2017, while profit grew 14.24% and margin declined.
- Furniture's margin is only 2.49%; Tables, Bookcases and Supplies lose money.
- Central is profitable overall, but Central Furniture loses money.
- Discounts above 20% are associated with negative aggregate margins.
- November, December and September are the strongest calendar months.

The [Power BI build guide](powerbi/POWERBI_BUILD_GUIDE.md) documents the model and optional extensions.
