require "../pg_spec_helper"

describe "PG CASE expressions" do
  it "formats and evaluates CASE WHEN branches" do
    status = Focus::PG.case_when(
      Employees.name.eq(Focus::PG.string("vince")),
      Focus::PG.string("employee")
    ).when(
      Employees.name.eq(Focus::PG.string("marry")),
      Focus::PG.string("trainee")
    ).else(Focus::PG.string("unknown"))

    query = Employees.select(status.aliased("status"))
      .where(Employees.name.eq(Focus::PG.string("vince")))

    query.to_sql.should eq("SELECT CASE WHEN (employees.name = $1) THEN $2 WHEN (employees.name = $3) THEN $4 ELSE $5 END AS status FROM employees WHERE employees.name = $6")
    query.query_one(PG_DATABASE, as: String).should eq("employee")
  end
end
