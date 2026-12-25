require "../../sqlite_spec_helper"

describe "SQLite conditional functions" do
  it "greatest and least ignore null arguments" do
    greatest = Focus::SQLite.greatest(
      Focus::SQLite.int32(3),
      Focus::SQLite.null,
      Focus::SQLite.int32(5)
    )
    least = Focus::SQLite.least(
      Focus::SQLite.int32(3),
      Focus::SQLite.null,
      Focus::SQLite.int32(5)
    )

    stmt = Focus::SQLite.select(greatest, least)
    stmt.to_sql.should eq(formatted(<<-SQL))
      SELECT MAX(COALESCE(?, NULL, ?), COALESCE(NULL, ?, ?), COALESCE(?, ?, NULL)), MIN(COALESCE(?, NULL, ?), COALESCE(NULL, ?, ?), COALESCE(?, ?, NULL))
      SQL
    stmt.query_one(SQLITE_DATABASE, as: {Int32, Int32}).should eq({5, 3})
  end

  it "returns null when all greatest or least arguments are null" do
    greatest = Focus::SQLite.greatest(Focus::SQLite.null, Focus::SQLite.null)
    least = Focus::SQLite.least(Focus::SQLite.null, Focus::SQLite.null)

    stmt = Focus::SQLite.select(greatest, least)
    stmt.to_sql.should eq(formatted(<<-SQL))
      SELECT MAX(COALESCE(NULL, NULL), COALESCE(NULL, NULL)), MIN(COALESCE(NULL, NULL), COALESCE(NULL, NULL))
      SQL
    stmt.query_one(SQLITE_DATABASE, as: {Int32?, Int32?}).should eq({nil, nil})
  end
end
