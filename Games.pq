let
    Source = Csv.Document(File.Contents(GamesPath), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    EmptyToNull = Table.ReplaceValue(Headers, "", null, Replacer.ReplaceValue, Table.ColumnNames(Headers)),
    Types = Table.TransformColumnTypes(EmptyToNull,{
        {"row_id", Int64.Type}, {"title", type text}, {"platform", type text},
        {"genre", type text}, {"publisher", type text}, {"developer", type text},
        {"release_date", type date}, {"release_year", Int64.Type},
        {"sales_m", Currency.Type}, {"na_m", Currency.Type}, {"jp_m", Currency.Type},
        {"pal_m", Currency.Type}, {"other_m", Currency.Type}, {"critic_score", Currency.Type},
        {"sales_key_count", Int64.Type}, {"score_band", type text}, {"band_order", Int64.Type}
    }, "en-US")
in
    Types
