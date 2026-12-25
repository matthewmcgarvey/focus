require "../spec_helper"
require "../../src/focus/pg"

describe "Focus::PG full-text search" do
  it "builds a tsvector document and plainto_tsquery match" do
    table = Focus::PG::Table.new(
      nil,
      "videos",
      nil,
      [
        Focus::StringColumn.new("title", "videos"),
        Focus::StringColumn.new("author", "videos"),
      ].select(Focus::Expression)
    )
    document = Focus::PG.to_tsvector(table.columns[0].as(Focus::StringColumn))
      .concat(Focus::PG.to_tsvector(table.columns[1].as(Focus::StringColumn)))
    query = Focus::PG.plainto_tsquery(Focus::PG.string("music and live"))

    statement = table.select.where(document.matches(query))
    sql, args = statement.to_sql_with_args

    sql.should eq(
      "SELECT * FROM videos WHERE to_tsvector(videos.title) || to_tsvector(videos.author) @@ plainto_tsquery($1)"
    )
    args.should eq(["music and live"] of DB::Any)
  end
end
