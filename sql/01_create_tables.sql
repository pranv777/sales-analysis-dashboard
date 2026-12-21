-- =====================================================================
-- 01_create_tables.sql
-- Creates the single fact table that holds the cleaned Superstore data.
-- Dialect: SQLite (works as-is in DB Browser for SQLite). MySQL / PostgreSQL /
-- SQL Server notes are in sql/README_SQL.md.
-- =====================================================================

DROP TABLE IF EXISTS superstore_sales;

CREATE TABLE superstore_sales (
    row_id          INTEGER PRIMARY KEY,
    order_id        TEXT    NOT NULL,
    order_date      DATE    NOT NULL,      -- ISO format YYYY-MM-DD
    ship_date       DATE    NOT NULL,
    ship_mode       TEXT,
    customer_id     TEXT    NOT NULL,
    customer_name   TEXT,
    segment         TEXT,
    country         TEXT,
    city            TEXT,
    state           TEXT,
    postal_code     TEXT,
    region          TEXT    NOT NULL,
    product_id      TEXT    NOT NULL,
    category        TEXT    NOT NULL,
    sub_category    TEXT    NOT NULL,
    product_name    TEXT    NOT NULL,
    sales           REAL    NOT NULL,
    quantity        INTEGER NOT NULL,
    discount        REAL    NOT NULL,
    profit          REAL    NOT NULL,
    -- helper columns created during the cleaning step
    order_year      INTEGER,
    order_month     INTEGER,
    month_name      TEXT,
    order_quarter   TEXT,
    year_month      TEXT,
    delivery_days   INTEGER,
    profit_margin   REAL
);

CREATE INDEX idx_sales_order_date ON superstore_sales(order_date);
CREATE INDEX idx_sales_region     ON superstore_sales(region);
CREATE INDEX idx_sales_category   ON superstore_sales(category, sub_category);
CREATE INDEX idx_sales_product    ON superstore_sales(product_id);

-- Load the data (pick ONE):
--   a) SQLite CLI from project root: .read sql/run_pipeline.sql
--   b) SQLite CLI:  .mode csv   then   .import --skip 1 data/cleaned/superstore_cleaned.csv superstore_sales
--   c) DB Browser for SQLite: File > Import > Table from CSV file

