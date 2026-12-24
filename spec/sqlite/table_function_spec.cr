require "../sqlite_spec_helper"

describe "SQLite table-valued functions" do
  it "selects from an aliased table-valued function" do
    items = Focus::SQLite.table_function("json_each", Focus::SQLite.string("[1,2,3]"))
      .aliased("item")
    value = Focus::IntColumn(Int32).new("value", "item")
    query = Focus::SQLite.select(value).from(items)

    query.to_sql.should eq("SELECT item.value FROM json_each(?) AS item")
    query.query_all(SQLITE_DATABASE, as: Int32).should eq([1, 2, 3])
  end
end
