require "../sqlite_spec_helper"

describe "SQLite EXISTS subqueries" do
  it "evaluates EXISTS and NOT EXISTS expressions" do
    matching_subquery = Employees.select(Employees.id)
      .where(Employees.name.eq(Focus::SQLite.string("vince")))
    missing_subquery = Employees.select(Employees.id)
      .where(Employees.name.eq(Focus::SQLite.string("nobody")))

    exists_query = Focus::SQLite.select(Focus::SQLite.exists(matching_subquery))
    exists_query.to_sql.should eq("SELECT EXISTS (SELECT employees.id FROM employees WHERE employees.name = ?)")
    exists_query.query_one(SQLITE_DATABASE, as: Bool).should be_true

    missing_exists_query = Focus::SQLite.select(Focus::SQLite.exists(missing_subquery))
    missing_exists_query.query_one(SQLITE_DATABASE, as: Bool).should be_false

    not_exists_query = Focus::SQLite.select(Focus::SQLite.not_exists(missing_subquery))
    not_exists_query.to_sql.should eq("SELECT NOT EXISTS (SELECT employees.id FROM employees WHERE employees.name = ?)")
    not_exists_query.query_one(SQLITE_DATABASE, as: Bool).should be_true

    matching_not_exists_query = Focus::SQLite.select(Focus::SQLite.not_exists(matching_subquery))
    matching_not_exists_query.query_one(SQLITE_DATABASE, as: Bool).should be_false
  end
end
