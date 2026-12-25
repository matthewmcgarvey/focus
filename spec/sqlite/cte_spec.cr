require "../sqlite_spec_helper"

describe "common table expressions" do
  it "works" do
    cte = Employees.select(Employees.id, Employees.name).as_cte("managers")
    cte_manager_id = Employees.id.from(cte)
    cte_manager_name = Employees.name.from(cte).aliased("manager_name")
    query = Focus::SQLite.with(cte).statement(
      Employees.join(cte, on: cte_manager_id.eq(Employees.manager_id)).select(Employees.name, cte_manager_name)
    )

    expected_sql = <<-SQL
      WITH managers AS
        (SELECT employees.id, employees.name FROM employees)
      SELECT employees.name, managers.name AS manager_name
      FROM employees
      INNER JOIN managers ON managers.id = employees.manager_id
      SQL
    query.to_sql.should eq(formatted(expected_sql))
    results = query.query_all(SQLITE_DATABASE, {String, String})
    results.should eq([{"marry", "vince"}, {"penny", "tom"}])
  end

  it "supports recursive CTEs" do
    roots = Employees.select(Employees.id).where(Employees.manager_id.is_null)
    employee_tree_ref = roots.as_cte("employee_tree")
    recursive_step = Employees.select(Employees.id).from(
      Employees.join(
        employee_tree_ref,
        on: Employees.manager_id.eq(Employees.id.from(employee_tree_ref))
      )
    )
    employee_tree = roots.union_all(recursive_step).as_cte("employee_tree")
    query = Focus::SQLite.with_recursive(employee_tree).statement(
      employee_tree.select(Focus::SQLite.count)
    )

    query.to_sql.should eq(
      "WITH RECURSIVE employee_tree AS (SELECT employees.id FROM employees WHERE employees.manager_id IS NULL UNION ALL SELECT employees.id FROM employees INNER JOIN employee_tree ON employees.manager_id = employee_tree.id) SELECT COUNT(*) FROM employee_tree"
    )
    query.query_one(SQLITE_DATABASE, as: Int32).should eq(4)
  end
end
