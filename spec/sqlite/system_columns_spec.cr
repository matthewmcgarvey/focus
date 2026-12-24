require "../sqlite_spec_helper"

describe "Focus::SQLite system columns" do
  it "selects SQLite's rowid pseudo-column" do
    rowid = Employees.rowid
    query = Employees.select(rowid).order_by(rowid.asc).limit(1)

    sql, args = query.to_sql_with_args
    sql.should eq("SELECT employees.rowid FROM employees ORDER BY employees.rowid ASC LIMIT ?")
    args.should eq([1] of DB::Any)
    query.query_one(SQLITE_DATABASE, as: Int64).should eq(1_i64)
  end

  it "qualifies rowid with the table alias" do
    employees = Employees.aliased("e")
    rowid = employees.rowid
    query = employees.select(rowid)

    query.to_sql.should eq("SELECT e.rowid FROM employees e")
  end
end
