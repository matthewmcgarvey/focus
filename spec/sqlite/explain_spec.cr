require "../sqlite_spec_helper"

describe "SQLite EXPLAIN" do
  it "supports EXPLAIN and EXPLAIN QUERY PLAN wrappers" do
    query = Employees.select(Employees.id)
      .where(Employees.id.eq(Focus::SQLite.int32(1)))

    explain = query.explain
    explain_sql, explain_args = explain.to_sql_with_args
    explain_sql.should eq("EXPLAIN SELECT employees.id FROM employees WHERE employees.id = ?")
    explain_args.should eq([1])

    query_plan = query.explain_query_plan
    plan_sql, plan_args = query_plan.to_sql_with_args
    plan_sql.should eq("EXPLAIN QUERY PLAN SELECT employees.id FROM employees WHERE employees.id = ?")
    plan_args.should eq([1])

    query_plan.query_all(SQLITE_DATABASE, as: {Int32, Int32, Int32, String}).should_not be_empty
  end
end
