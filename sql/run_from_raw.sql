-- SQLite CLI, from repository root: .read sql/run_from_raw.sql
-- Cleans the real Kaggle file, exports the shared CSV/audit, then refreshes all analyses.
-- superstore_import_utf8.csv is a UTF-8 encoding copy of the original Windows-1252 Kaggle CSV.
-- If the source changes, recreate that copy in Excel before running this driver.
-- Preserve original US date strings, decimal points and all 21 source columns.
.bail on
BEGIN IMMEDIATE;
.read sql/01_create_tables.sql
.read sql/00_create_raw_table.sql
.mode csv
.import --skip 1 data/raw/superstore_import_utf8.csv _raw_superstore
.read sql/00_clean_raw_data.sql
.read sql/08_powerbi_views.sql
COMMIT;
.headers on
.mode csv
.once data/cleaned/superstore_cleaned.csv
SELECT * FROM vw_sales_detail ORDER BY "Row ID";
.once data/cleaned/cleaning_log.csv
SELECT * FROM cleaning_log;
.read sql/run_pipeline.sql
