require "../pg_spec_helper"

describe "Focus::PG system columns" do
  it "compares xid system columns with integer expressions in PostgreSQL" do
    table = Focus::PG::Table.new("pg_catalog", "pg_class", nil, [] of Focus::Expression)
    query = table.select(table.xmax.eq(Focus::PG.int32(0))).limit(1)

    query.query_one(PG_DATABASE, as: Bool).should be_a(Bool)
  end
end
