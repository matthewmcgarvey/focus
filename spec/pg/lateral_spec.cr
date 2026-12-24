require "../pg_spec_helper"

describe "PG LATERAL subqueries and table-valued functions" do
  it "allows a lateral subquery to reference the preceding table" do
    outer_employees = Employees.aliased("outer_employee")
    manager_query = Employees.select(Employees.manager_id.aliased("manager_id"))
      .where(Employees.id.eq(outer_employees.id))
    manager = Focus::PG.lateral(manager_query, "manager")
    manager_id = Focus::IntColumn(Int32).new("manager_id", "manager")
    query = Focus::PG.select(outer_employees.id, manager_id)
      .from(outer_employees.left_join(manager, on: Focus::BoolLiteral.new(true)))
      .order_by(outer_employees.id.asc)

    query.to_sql.should eq("SELECT outer_employee.id, manager.manager_id FROM employees outer_employee LEFT JOIN LATERAL (SELECT employees.manager_id AS manager_id FROM employees WHERE employees.id = outer_employee.id) manager ON $1 ORDER BY outer_employee.id ASC")
    query.query_all(PG_DATABASE, as: {Int32, Int32?}).should eq([
      {1, nil},
      {2, 1},
      {3, nil},
      {4, 3},
    ])
  end

  it "selects from an aliased table-valued function" do
    series = Focus::PG.table_function(
      "unnest",
      Focus::PG.int32_array([1, 2, 3])
    ).aliased("series")
    value = Focus::IntColumn(Int32).new("series", "series")
    query = Focus::PG.select(value).from(series)

    query.to_sql.should eq("SELECT series.series FROM unnest(CAST(ARRAY[$1, $2, $3] AS INTEGER[])) AS series")
    query.query_all(PG_DATABASE, as: Int32).should eq([1, 2, 3])
  end
end
