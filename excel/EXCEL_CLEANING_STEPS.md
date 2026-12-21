# Excel cleaning, refresh and summary setup

**Current workbook:** refreshed from the real Kaggle data, with 9,994 rows, six reconciled core KPIs, a cleaning audit, the original three summary charts and eight native charts in `Report_Charts`. The seven PNGs in `analysis/charts/` were refreshed from those report charts (regional sales and margin share one PNG). The data and formulas are a saved snapshot, not an embedded Power Query connection.

To repeat the SQL route used for this refresh, follow `sql/README_SQL.md`. To make cleaning refreshable inside Excel, use the one-time connection setup below. The current last data row is **9995**; replace the older example range endpoint **10173** with **9995** when applying the mapping table to this refreshed workbook.

The supplied workbook is a saved snapshot with formulas and three charts. The M scripts provide repeatable cleaning inside Excel. Complete this one-time setup to connect the workbook to them; subsequent refreshes use **Data > Refresh All**. Keep a copy of the original workbook before restructuring sheets.

## 1. Create the cleaning query

1. Open `Superstore_Cleaned_and_Summary.xlsx` in Excel with Power Query support.
2. **Data > Get Data > From Other Sources > Blank Query > Advanced Editor**. Paste `power_query_clean.m`, change `ProjectFolder` to the repository's absolute folder, and name the query **Cleaning**. Choose **Close & Load To > Only Create Connection**.
3. Place `Sample - Superstore.csv` in `data/raw/`. The query reads that file as Windows-1252, preserves postal codes as text, normalizes whitespace, fixes Segment casing, converts US dates/numbers, removes exact duplicates, fills postal codes, removes unusable required values, sorts and renumbers rows, and adds time/delivery/margin fields.
4. Business-rule exceptions are counted and retained for review. Unparseable dates/numbers in required fields become null and their rows are removed; review the audit counts before proceeding.

## 2. Create data, audit and export queries

Create each as another blank query in Advanced Editor:

**Sales_Data** (typed dates and numbers for calculations):

```powerquery
let
    Source = Cleaning[Cleaned]
in
    Source
```

Load to a **new worksheet**, name the sheet `Sales_Table`, and rename the Excel table to **SalesData** in Table Design. Do not load it over `Cleaned_Data`: the old worksheet has a different helper-column layout.

**Cleaning_Audit**:

```powerquery
let
    Source = Cleaning[Log]
in
    Source
```

Load to a new worksheet `Audit_Refresh`. Compare with the old `Cleaning_Log`; after validation, use the new sheet as the current audit and label the old one as a snapshot.

**Sales_CSV**: paste `power_query_export.m` and load to a new worksheet `CSV_Export`. It has precisely the 28 fields expected by SQL/Power BI, with ISO text dates. Keep this table free of extra columns and totals.

To see the selected source, create a connection-only query with `= Cleaning[SourceFile]` in the formula bar.

## 3. Connect the existing KPI summary to the refreshable table

The original `Cleaned_Data` sheet uses 28 columns, including a final order flag. The new table uses the CSV schema: `Year-Month` is present and the flag is added as a 29th, Excel-only column. Do not paste the new 28 columns onto the old 28 columns.

1. In `SalesData`, add a column **New Order Flag** to the right. Enter this calculated-column formula (comma argument separators shown):

   ```excel
   =IF(COUNTIF(INDEX(SalesData[Order ID],1):[@[Order ID]],[@[Order ID]])=1,1,0)
   ```

   This marks each distinct order once without relying on adjacent rows. In query-table properties, enable filling formulas in columns adjacent to query data, if available. After a refresh, check that the calculated column covers every row. This column is not part of `Sales_CSV`.

2. Select only the used formula area of `KPI_Summary`. Use **Find and Replace**, look in **Formulas**, with “Match entire cell contents” unchecked. Replace each original data range with the matching structured reference below. The bundled workbook's final data row is 10173; if your copy differs, use its actual final row.

   | Find | Replace with |
   |---|---|
   | `Cleaned_Data!$R$2:$R$10173` | `SalesData[Sales]` |
   | `Cleaned_Data!$U$2:$U$10173` | `SalesData[Profit]` |
   | `Cleaned_Data!$S$2:$S$10173` | `SalesData[Quantity]` |
   | `Cleaned_Data!$V$2:$V$10173` | `SalesData[Order Year]` |
   | `Cleaned_Data!$W$2:$W$10173` | `SalesData[Order Month]` |
   | `Cleaned_Data!$M$2:$M$10173` | `SalesData[Region]` |
   | `Cleaned_Data!$O$2:$O$10173` | `SalesData[Category]` |
   | `Cleaned_Data!$P$2:$P$10173` | `SalesData[Sub-Category]` |
   | `Cleaned_Data!$AB$2:$AB$10173` | `SalesData[New Order Flag]` |

3. Core cards now use `=SUM(SalesData[Sales])`, `=SUM(SalesData[Profit])`, `=IF(A4=0,0,B4/A4)`, `=SUM(SalesData[New Order Flag])`, `=IF(D4=0,0,A4/D4)` and `=SUM(SalesData[Quantity])`. Excel 365 users can independently check orders with `=ROWS(UNIQUE(SalesData[Order ID]))`.
4. The existing `SUMIFS` summary formulas continue to calculate from the expanding table. The three existing charts reference the summary tables and follow their values. Use **Formulas > Calculation Options > Automatic** and recalculate.
5. Update summary labels if the source introduces new years, regions, categories or sub-categories. Extend formulas and chart ranges when adding rows. Seasonality's year count must include every analysed year. Re-sort the sub-category summary by profit when rankings change. Fixed labels do not automatically expand when refreshing data.
6. Replace the workbook README's old source/refresh instructions with this workflow. Its old adjacent-order assumption is superseded by the `COUNTIF` flag. Update the seasonality note to reference the table flag. Keep the old `Cleaned_Data` sheet as an explicitly labelled snapshot until you confirm no formulas depend on it, or remove it after checking dependencies.

Global flags assume each order belongs to one year and one region for grouped order counts. If the replacement dataset violates that assumption, use distinct-count PivotTables/Data Model measures or the SQL grouped distinct counts.

## 4. Refresh and export

1. Replace/add the raw file and choose **Data > Refresh All**. Wait for all queries to finish. Review `Audit_Refresh`, row counts and rule exceptions.
2. Confirm the flag fills every table row and the summary contains all source dimensions. Recalculate. Reconcile sales, profit, weighted margin, distinct orders, AOV and units with SQL after its refresh.
3. Activate `CSV_Export` and **Save a Copy / Save As > CSV UTF-8** to `data/cleaned/superstore_cleaned.csv`. Export only that sheet; retain the master `.xlsx`. If Save As changes the open file type, close the CSV and return to the master workbook without replacing it.
4. Export `Audit_Refresh` similarly as `data/cleaned/cleaning_log.csv`.
5. Confirm the exported header and order against `data/README.md`. Excel exports using regional separators: check that the delimiter is comma, numeric decimals use a dot, dates are ISO and there are no currency/percent symbols in numeric fields. If needed, configure regional separators before exporting. Do not save the CSV again after opening it directly in Excel, which can change dates/postal codes.
6. Run SQL as described in `sql/README_SQL.md`, then refresh Power BI and manually update recommendations.

## 5. Formula and chart features

For the original workbook's formula-based helper columns, the equivalents are `YEAR`, `MONTH`, `TEXT(date,"mmm")`, `"Q"&ROUNDUP(MONTH(date)/3,0)`, ship date minus order date, and profit divided by sales. The new cleaning query supplies these fields directly; the summary remains formula-based.

Add PivotTables from `SalesData` for product/sub-category profitability, discounts, customers and monthly trends. Weighted margin is total profit / total sales, never the average of row margins. Use the Data Model's distinct count for order counts in arbitrary category/segment groupings. Follow `analysis/REFRESH_REPORTS.md` to retain all seven report visuals using Excel or Power BI.
