// Name this Excel query Sales_CSV. Load to a separate worksheet.
// Text dates ensure the exported CSV has ISO dates regardless of cell formatting.
let
    Source = Cleaning[Cleaned],
    ISO = Table.TransformColumns(Source, {
        {"Order Date", each Date.ToText(_, "yyyy-MM-dd", "en-US"), type text},
        {"Ship Date", each Date.ToText(_, "yyyy-MM-dd", "en-US"), type text}
    })
in
    ISO
