// =====================================================================
// power_query_load.m  -  Power BI: Home > Transform data > New Source > Blank Query > Advanced Editor
// 1) Paste this whole script.   2) Edit FilePath below to where you saved the cleaned CSV.
// Result: a typed table named Sales (rename the query to "Sales").
// =====================================================================
let
    FilePath = "C:\Users\Pranav\Documents\Pranav\Resume_Projects\DataAnalytics\sales-analysis-dashboard\data\cleaned\superstore_cleaned.csv",

    Source   = Csv.Document(File.Contents(FilePath),
                  [Delimiter = ",", Columns = 28, Encoding = 65001, QuoteStyle = QuoteStyle.Csv]),
    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),

    Typed = Table.TransformColumnTypes(Promoted, {
        {"Row ID", Int64.Type},           {"Order ID", type text},
        {"Order Date", type date},        {"Ship Date", type date},
        {"Ship Mode", type text},         {"Customer ID", type text},
        {"Customer Name", type text},     {"Segment", type text},
        {"Country", type text},           {"City", type text},
        {"State", type text},             {"Postal Code", type text},
        {"Region", type text},            {"Product ID", type text},
        {"Category", type text},          {"Sub-Category", type text},
        {"Product Name", type text},      {"Sales", type number},
        {"Quantity", Int64.Type},         {"Discount", type number},
        {"Profit", type number},          {"Order Year", Int64.Type},
        {"Order Month", Int64.Type},      {"Month Name", type text},
        {"Order Quarter", type text},     {"Year-Month", type text},
        {"Delivery Days", Int64.Type},    {"Profit Margin %", type number}
    }, "en-US"),
    // Keep the row-level column distinct from the weighted Profit Margin % measure.
    Renamed = Table.RenameColumns(Typed, {{"Profit Margin %", "Row Profit Margin %"}})
in
    Renamed

// ---------------------------------------------------------------------
// ALTERNATIVE - connect to SQL instead of the CSV (same numbers):
//   SQL Server : Home > Get data > SQL Server database > pick view vw_sales_detail
//   MySQL / PostgreSQL : Get data > MySQL / PostgreSQL database
//   SQLite : install the SQLite ODBC driver, then Get data > ODBC
// ---------------------------------------------------------------------

