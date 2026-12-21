# Data

| Path | Contents |
|---|---|
| `raw/Sample - Superstore.csv` | Downloaded Kaggle file, Windows-1252, unchanged |
| `raw/superstore_import_utf8.csv` | Encoding-only UTF-8 copy for SQLite imports |
| `cleaned/superstore_cleaned.csv` | Shared cleaned source, currently refreshed through native SQL |
| `cleaned/cleaning_log.csv` | Audit for the current cleaning run |
| `sales.db` | SQLite database refreshed using the SQL driver or a SQL client |

The current workbook, database, query outputs, charts and Power BI report use the downloaded Kaggle file: **9,994 rows, 2014–2017**. Sales total **$2,297,200.86**, profit **$286,397.02**, and distinct orders **5,009**.

For native SQL cleaning, run `sql/run_from_raw.sql` using the supplied UTF-8 copy. If the original source changes, recreate the encoding-only copy in Excel: import with Windows-1252, preserve the original 21 columns and US date strings as text, then export as CSV UTF-8 with comma separators and decimal points. SQLite's CSV importer does not transcode Windows-1252 characters. Preserve full Sales and Profit precision in both cleaning routes.

The Excel query expects `raw/Sample - Superstore.csv` from Kaggle's Superstore Dataset by vivek468. Set `ProjectFolder` in `excel/power_query_clean.m` and inspect `Cleaning[SourceFile]` to confirm the filename.

## Export contract

SQL and Power BI expect these **28 columns in this order**:

Row ID, Order ID, Order Date, Ship Date, Ship Mode, Customer ID, Customer Name, Segment, Country, City, State, Postal Code, Region, Product ID, Category, Sub-Category, Product Name, Sales, Quantity, Discount, Profit, Order Year, Order Month, Month Name, Order Quarter, Year-Month, Delivery Days, Profit Margin %.

Use `excel/power_query_export.m` for the `Sales_CSV` query: dates become ISO text (`yyyy-MM-dd`). Export CSV UTF-8 with a comma delimiter, decimal points, one header row and no totals row. Postal codes stay text; missing ones become `Unknown`. Do not export the Excel-only `New Order Flag`. Follow `excel/EXCEL_CLEANING_STEPS.md`.
