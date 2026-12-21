# SQL analysis and refresh

Use the SQLite command-line client for one import/export run, or DB Browser for SQLite for a graphical workflow.

The current database/results have been refreshed from the real Kaggle CSV. **To repeat that entire run**, start `sqlite3 data/sales.db` from the project root and enter `.read sql/run_from_raw.sql`. This uses `data/raw/superstore_import_utf8.csv`, an encoding-only copy of the downloaded file, cleans it with `00_clean_raw_data.sql`, exports the cleaned CSV/audit, and runs all 32 analyses. When replacing the source, recreate the UTF-8 copy in Excel as described in `data/README.md`. The original Kaggle CSV remains unchanged. Source numbers are not rounded during cleaning.

| File | Purpose |
|---|---|
| `00_create_raw_table.sql` | Text staging table for the 21 raw fields |
| `00_clean_raw_data.sql` | Native SQL cleaning, helper fields and audit log |
| `run_from_raw.sql` | Complete real-data SQL cleaning and analysis workflow |
| `01_create_tables.sql` | Recreates sales table/indexes |
| `02_data_quality_checks.sql` | Counts, missing values, business rules, repeated order/product pairs |
| `03_kpis.sql` | Overall/year/segment/shipping KPIs |
| `04_trends_growth.sql` | Growth, monthly/quarterly/yearly trends, moving average, cumulative sales |
| `05_product_category_region.sql` | Products, categories, geography and discounts |
| `06_seasonality.sql` | Monthly index, quarterly share, weekdays |
| `07_customer_segment_analysis.sql` | Frequency, top customers, Pareto contribution |
| `08_powerbi_views.sql` | Detail and aggregate views |
| `run_pipeline.sql` | SQLite shell driver: import plus individual CSV exports |
| `results/` | Saved result CSVs |

## SQLite command-line workflow

1. Refresh Excel and export the cleaned CSV as described in `excel/EXCEL_CLEANING_STEPS.md`. Verify its column order, UTF-8 encoding, comma delimiter, decimal points and ISO dates.
2. Open a terminal **in the project root**, then start:

   ```text
   sqlite3 data/sales.db
   ```

3. At the `sqlite>` prompt enter:

   ```text
   .read sql/run_pipeline.sql
   ```

4. Inspect `sql/results/dq_*.csv`, reconcile `kpi_overall.csv` with Excel, then enter `.quit`.

Use SQLite CLI 3.32 or later for `.import --skip 1`. Run only after exporting the CSV. The driver replaces `superstore_sales` and overwrites named result CSVs. Import and view creation run in a transaction with `.bail on`. If a step fails, exit the CLI to roll back any open transaction, fix the input and rerun. CSV exports occur individually after commit; if an export fails, rerun before using the result set.

The driver repeats the named SELECT statements from 02–07 so `.once` can export each result separately. When changing an analytical query, update its matching driver block too. Dot commands belong to the SQLite CLI, not the DB Browser Execute SQL tab.

## Graphical SQL-client workflow

1. Open `data/sales.db` in DB Browser for SQLite, then run `01_create_tables.sql` in Execute SQL. This clears the analysis table.
2. Use **File > Import > Table from CSV file**, choose the cleaned CSV, and select the existing `superstore_sales` table. Confirm importing into that table. Set first row as headers, UTF-8 and comma separator. Map the 28 CSV fields to the existing 28 fields **by column order**; CSV display names have spaces while SQL names use underscores. Check the preview before import.
3. Run `08_powerbi_views.sql` and write changes. In files 02–07, select and execute each `-- QUERY: name` statement individually. Export its result grid, including headers, as UTF-8 to `sql/results/name.csv`.
4. Review quality checks and KPI reconciliation before refreshing reports.

Repeated order/product pairs are review signals, not proof of exact duplicates. Exact-row deduplication happens in Excel; investigate exceptions before removing line items.

## Other databases and Power BI

The driver is SQLite-specific. PostgreSQL, MySQL and SQL Server require their own CSV import, date-function/type and row-limit adaptations. Power BI can load the cleaned CSV directly. SQLite connections require a compatible ODBC driver. The CSV route preserves the display column names expected by the DAX measures.
