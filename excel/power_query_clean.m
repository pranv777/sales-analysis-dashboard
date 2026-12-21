// Excel: create a blank query named Cleaning, paste this into Advanced Editor.
// Edit ProjectFolder. This query returns a record; load its fields with the
// three companion queries documented in EXCEL_CLEANING_STEPS.md.
let
    ProjectFolder = "C:\Users\Pranav\Documents\Pranav\Resume_Projects\DataAnalytics\sales-analysis-dashboard",
    RawFolder = ProjectFolder & "\data\raw\",
    FileName = "Sample - Superstore.csv",
    Source = Csv.Document(File.Contents(RawFolder & FileName),
        [Delimiter=",", Encoding=1252, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    BaseColumns = {"Row ID", "Order ID", "Order Date", "Ship Date", "Ship Mode",
        "Customer ID", "Customer Name", "Segment", "Country", "City", "State",
        "Postal Code", "Region", "Product ID", "Category", "Sub-Category",
        "Product Name", "Sales", "Quantity", "Discount", "Profit"},
    Raw = Table.SelectColumns(Headers, BaseColumns),
    Normalize = (v as nullable text) as nullable text =>
        if v = null then null else Text.Combine(
            List.Select(Text.SplitAny(Text.Trim(v), " " & Character.FromNumber(9) &
                Character.FromNumber(10) & Character.FromNumber(13)), each _ <> ""), " "),
    Trimmed = Table.TransformColumns(Raw,
        List.Transform(BaseColumns, each {_, Normalize, type nullable text})),
    WhitespaceCount = List.Sum(List.Transform(BaseColumns, (c) =>
        List.Count(List.Select(List.Zip({Table.Column(Raw,c), Table.Column(Trimmed,c)}),
            each _{0} <> _{1})))),
    CaseCount = Table.RowCount(Table.SelectRows(Trimmed,
        each [Segment] <> Text.Proper([Segment], "en-US"))),
    Cased = Table.TransformColumns(Trimmed,
        {{"Segment", each if _ = null then null else Text.Proper(_, "en-US"), type nullable text}}),
    ToDate = (v as nullable text) as nullable date =>
        try Date.FromText(v, [Format="M/d/yyyy", Culture="en-US"]) otherwise null,
    ToNumber = (v as nullable text) as nullable number =>
        try Number.FromText(v, "en-US") otherwise null,
    Typed = Table.TransformColumns(Cased, {
        {"Row ID", ToNumber, Int64.Type},
        {"Order Date", ToDate, type nullable date}, {"Ship Date", ToDate, type nullable date},
        {"Sales", ToNumber, type nullable number}, {"Quantity", ToNumber, Int64.Type},
        {"Discount", ToNumber, type nullable number}, {"Profit", ToNumber, type nullable number}}),
    InvalidDates = List.Count(List.Select(Typed[Order Date], each _ = null)) +
        List.Count(List.Select(Typed[Ship Date], each _ = null)),
    DistinctRows = Table.Distinct(Typed),
    MissingPostal = Table.RowCount(Table.SelectRows(DistinctRows,
        each [Postal Code] = null or [Postal Code] = "")),
    Postal = Table.TransformColumns(DistinctRows, {{"Postal Code",
        each if _ = null or _ = "" then "Unknown" else _, type text}}),
    Valid = Table.SelectRows(Postal, each [Order Date] <> null and [Ship Date] <> null
        and [Sales] <> null and [Quantity] <> null and [Profit] <> null),
    Sorted = Table.Sort(Valid, {{"Order Date", Order.Ascending}, {"Order ID", Order.Ascending},
        {"Row ID", Order.Ascending}}),
    Renumbered = Table.AddIndexColumn(Table.RemoveColumns(Sorted, {"Row ID"}), "Row ID", 1, 1, Int64.Type),
    Ordered = Table.ReorderColumns(Renumbered, BaseColumns),
    Year = Table.AddColumn(Ordered, "Order Year", each Date.Year([Order Date]), Int64.Type),
    Month = Table.AddColumn(Year, "Order Month", each Date.Month([Order Date]), Int64.Type),
    MonthName = Table.AddColumn(Month, "Month Name", each Date.ToText([Order Date], "MMM", "en-US"), type text),
    Quarter = Table.AddColumn(MonthName, "Order Quarter", each "Q" & Text.From(Date.QuarterOfYear([Order Date])), type text),
    YearMonth = Table.AddColumn(Quarter, "Year-Month", each Date.ToText([Order Date], "yyyy-MM", "en-US"), type text),
    Days = Table.AddColumn(YearMonth, "Delivery Days", each Duration.Days([Ship Date]-[Order Date]), Int64.Type),
    Margin = Table.AddColumn(Days, "Profit Margin %", each
        if [Sales] = 0 then null else Number.Round([Profit]/[Sales], 4, RoundingMode.ToEven), type nullable number),
    Cleaned = Margin,
    Log = #table(type table [Check=text, Count=Int64.Type], {
        {"Rows loaded", Table.RowCount(Raw)},
        {"Cells with extra whitespace fixed", WhitespaceCount},
        {"Segment values re-cased", CaseCount},
        {"Unparseable dates", InvalidDates},
        {"Exact duplicate rows removed", Table.RowCount(Typed)-Table.RowCount(DistinctRows)},
        {"Missing Postal Codes set to 'Unknown'", MissingPostal},
        {"Rows removed for missing/invalid required values", Table.RowCount(Postal)-Table.RowCount(Valid)},
        {"Rows where Ship Date < Order Date (flagged, kept)", Table.RowCount(Table.SelectRows(Valid, each [Ship Date]<[Order Date]))},
        {"Rows with Sales <= 0 (flagged)", Table.RowCount(Table.SelectRows(Valid, each [Sales]<=0))},
        {"Rows with Quantity <= 0 (flagged)", Table.RowCount(Table.SelectRows(Valid, each [Quantity]<=0))},
        {"Rows with missing/out-of-range Discount (flagged)", Table.RowCount(Table.SelectRows(Valid,
            each [Discount]=null or [Discount]<0 or [Discount]>1))},
        {"Rows in cleaned dataset", Table.RowCount(Cleaned)}
    })
in
    [Cleaned=Cleaned, Log=Log, SourceFile=FileName]

