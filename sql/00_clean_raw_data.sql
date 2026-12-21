-- Native SQLite cleaning for the downloaded Kaggle CSV.
-- Preserve original Sales/Profit precision; round only final report displays.
DROP TABLE IF EXISTS _normalized_superstore;
CREATE TEMP TABLE _normalized_superstore AS SELECT
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(row_id,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS row_id,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(order_id,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS order_id,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(order_date,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS order_date,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(ship_date,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS ship_date,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(ship_mode,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS ship_mode,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(customer_id,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS customer_id,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(customer_name,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS customer_name,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(segment,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS segment,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(country,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS country,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(city,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS city,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(state,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS state,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(postal_code,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS postal_code,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(region,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS region,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(product_id,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS product_id,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(category,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS category,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(sub_category,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS sub_category,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(product_name,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS product_name,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(sales,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS sales,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(quantity,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS quantity,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(discount,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS discount,
    replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(profit,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') AS profit
FROM _raw_superstore;
DROP TABLE IF EXISTS _typed_superstore;
CREATE TEMP TABLE _typed_superstore AS SELECT
    CAST(NULLIF(row_id,'') AS INTEGER) AS row_id,
    order_id,
    date(substr(order_date,-4)||'-'||printf('%02d',CAST(substr(order_date,1,instr(order_date,'/')-1) AS INTEGER))||'-'||printf('%02d',CAST(substr(substr(order_date,instr(order_date,'/')+1),1,instr(substr(order_date,instr(order_date,'/')+1),'/')-1) AS INTEGER))) AS order_date,
    date(substr(ship_date,-4)||'-'||printf('%02d',CAST(substr(ship_date,1,instr(ship_date,'/')-1) AS INTEGER))||'-'||printf('%02d',CAST(substr(substr(ship_date,instr(ship_date,'/')+1),1,instr(substr(ship_date,instr(ship_date,'/')+1),'/')-1) AS INTEGER))) AS ship_date,
    ship_mode,
    customer_id,
    customer_name,
    CASE lower(segment) WHEN 'consumer' THEN 'Consumer' WHEN 'corporate' THEN 'Corporate' WHEN 'home office' THEN 'Home Office' ELSE segment END AS segment,
    country,
    city,
    state,
    postal_code,
    region,
    product_id,
    category,
    sub_category,
    product_name,
    CAST(NULLIF(sales,'') AS REAL) AS sales,
    CAST(NULLIF(quantity,'') AS INTEGER) AS quantity,
    CAST(NULLIF(discount,'') AS REAL) AS discount,
    CAST(NULLIF(profit,'') AS REAL) AS profit
FROM _normalized_superstore;
DROP TABLE IF EXISTS _distinct_superstore;
CREATE TEMP TABLE _distinct_superstore AS SELECT DISTINCT * FROM _typed_superstore;
DROP TABLE IF EXISTS _valid_superstore;
CREATE TEMP TABLE _valid_superstore AS SELECT * FROM _distinct_superstore
WHERE order_date IS NOT NULL AND ship_date IS NOT NULL AND sales IS NOT NULL
  AND quantity IS NOT NULL AND profit IS NOT NULL;
DELETE FROM superstore_sales;
INSERT INTO superstore_sales
SELECT ROW_NUMBER() OVER (ORDER BY order_date,order_id,row_id),order_id,order_date,ship_date,
       ship_mode,customer_id,customer_name,segment,country,city,state,
       COALESCE(NULLIF(postal_code,''),'Unknown'),region,product_id,category,sub_category,product_name,
       sales,quantity,discount,profit,
       CAST(strftime('%Y',order_date) AS INTEGER),CAST(strftime('%m',order_date) AS INTEGER),
       substr('JanFebMarAprMayJunJulAugSepOctNovDec',3*(CAST(strftime('%m',order_date) AS INTEGER)-1)+1,3),
       'Q'||((CAST(strftime('%m',order_date) AS INTEGER)+2)/3),strftime('%Y-%m',order_date),
       CAST(julianday(ship_date)-julianday(order_date) AS INTEGER),ROUND(profit/NULLIF(sales,0),4)
FROM _valid_superstore;
DROP TABLE IF EXISTS cleaning_log;
CREATE TABLE cleaning_log ("Check" TEXT, "Count" INTEGER);
INSERT INTO cleaning_log VALUES
 ('Rows loaded',(SELECT COUNT(*) FROM _raw_superstore)),
 ('Cells with extra whitespace fixed',(SELECT SUM(CASE WHEN row_id<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(row_id,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN order_id<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(order_id,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN order_date<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(order_date,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN ship_date<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(ship_date,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN ship_mode<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(ship_mode,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN customer_id<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(customer_id,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN customer_name<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(customer_name,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN segment<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(segment,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN country<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(country,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN city<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(city,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN state<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(state,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN postal_code<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(postal_code,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN region<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(region,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN product_id<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(product_id,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN category<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(category,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN sub_category<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(sub_category,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN product_name<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(product_name,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN sales<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(sales,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN quantity<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(quantity,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN discount<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(discount,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END+CASE WHEN profit<>replace(replace(replace(replace(replace(replace(trim(replace(replace(replace(profit,char(9),' '),char(10),' '),char(13),' ')),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' '),'  ',' ') THEN 1 ELSE 0 END) FROM _raw_superstore)),
 ('Segment values re-cased',(SELECT COUNT(*) FROM _normalized_superstore WHERE segment<>(CASE lower(segment) WHEN 'consumer' THEN 'Consumer' WHEN 'corporate' THEN 'Corporate' WHEN 'home office' THEN 'Home Office' ELSE segment END))),
 ('Unparseable dates',(SELECT SUM((order_date IS NULL)+(ship_date IS NULL)) FROM _typed_superstore)),
 ('Exact duplicate rows removed',(SELECT (SELECT COUNT(*) FROM _typed_superstore)-COUNT(*) FROM _distinct_superstore)),
 ('Missing Postal Codes set to ''Unknown''',(SELECT COUNT(*) FROM _distinct_superstore WHERE postal_code IS NULL OR postal_code='')),
 ('Rows removed for missing/invalid required values',(SELECT (SELECT COUNT(*) FROM _distinct_superstore)-COUNT(*) FROM _valid_superstore)),
 ('Rows where Ship Date < Order Date (flagged, kept)',(SELECT COUNT(*) FROM superstore_sales WHERE ship_date<order_date)),
 ('Rows with Sales <= 0 (flagged)',(SELECT COUNT(*) FROM superstore_sales WHERE sales<=0)),
 ('Rows with Quantity <= 0 (flagged)',(SELECT COUNT(*) FROM superstore_sales WHERE quantity<=0)),
 ('Rows with missing/out-of-range Discount (flagged)',(SELECT COUNT(*) FROM superstore_sales WHERE discount IS NULL OR discount<0 OR discount>1)),
 ('Rows in cleaned dataset',(SELECT COUNT(*) FROM superstore_sales));
DROP TABLE _raw_superstore;
DROP TABLE _normalized_superstore;
DROP TABLE _typed_superstore;
DROP TABLE _distinct_superstore;
DROP TABLE _valid_superstore;
