require "../sqlite_spec_helper"

describe "Focus::SQLite full-text search" do
  it "builds an FTS5 table-wide MATCH expression" do
    table = Focus::SQLite::Table.new(nil, "documents", "d", [] of Focus::Expression)
    statement = table.select.where(Focus::SQLite.match(table, Focus::SQLite.string("live concert")))

    sql, args = statement.to_sql_with_args
    sql.should eq("SELECT * FROM documents d WHERE documents MATCH ?")
    args.should eq(["live concert"] of DB::Any)
  end

  it "matches a specific FTS5 column" do
    title = Focus::StringColumn.new("title", "d")
    statement = Focus::SQLite.select.where(Focus::SQLite.match(title, Focus::SQLite.string("live")))

    sql, args = statement.to_sql_with_args
    sql.should eq("SELECT * WHERE d.title MATCH ?")
    args.should eq(["live"] of DB::Any)
  end

  it "builds FTS5 ranking and excerpt functions" do
    table = Focus::SQLite::Table.new(nil, "documents", nil, [] of Focus::Expression)
    rank = Focus::SQLite.bm25(table, Focus::SQLite.float64(2.0))
    highlighted = Focus::SQLite.highlight(table, Focus::SQLite.int32(0), Focus::SQLite.string("<b>"), Focus::SQLite.string("</b>"))
    excerpt = Focus::SQLite.snippet(
      table,
      Focus::SQLite.int32(1),
      Focus::SQLite.string("<b>"),
      Focus::SQLite.string("</b>"),
      Focus::SQLite.string("..."),
      Focus::SQLite.int32(5)
    )
    statement = table.select(rank, highlighted, excerpt)

    sql, args = statement.to_sql_with_args
    sql.should eq("SELECT bm25(documents, ?), highlight(documents, ?, ?, ?), snippet(documents, ?, ?, ?, ?, ?) FROM documents")
    args.should eq([2.0, 0, "<b>", "</b>", 1, "<b>", "</b>", "...", 5] of DB::Any)
  end
end
