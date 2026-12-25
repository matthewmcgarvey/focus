require "../../spec_helper"
require "../../../src/focus/pg"

describe "Focus::PG system columns" do
  it "selects system columns without adding them to the table schema" do
    table = Focus::PG::Table.new(nil, "items", nil, [] of Focus::Expression)
    query = table.select(table.xmin, table.xmax, table.cmin, table.cmax, table.ctid, table.tableoid)

    query.to_sql.should eq(
      "SELECT items.xmin, items.xmax, items.cmin, items.cmax, items.ctid, items.tableoid FROM items"
    )
    table.columns.should be_empty
  end

  it "qualifies system columns with a table alias" do
    table = Focus::PG::Table.new(nil, "items", "i", [] of Focus::Expression)
    query = table.select(table.xmax).where(table.xmax.eq(Focus::PG.int32(0)))

    sql, args = query.to_sql_with_args
    sql.should eq("SELECT i.xmax FROM items i WHERE i.xmax = $1")
    args.should eq([0] of DB::Any)
  end

  it "casts ctid string values to PostgreSQL tid" do
    table = Focus::PG::Table.new(nil, "items", nil, [] of Focus::Expression)
    query = table.select.where(table.ctid.eq(Focus::PG.string("(0,1)")))

    sql, args = query.to_sql_with_args
    sql.should eq("SELECT * FROM items WHERE items.ctid = CAST($1 AS TID)")
    args.should eq(["(0,1)"] of DB::Any)
  end
end
