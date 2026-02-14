require "../sqlite_spec_helper"

describe "window functions" do
  it "allows window function with no arguments" do
    stmt = Employees.select(
      Employees.department_id,
      Focus::SQLite.avg(Employees.salary).over)
    expected_sql = formatted(<<-SQL)
        SELECT employees.department_id, AVG(employees.salary) OVER ()
        FROM employees
      SQL
    stmt.to_sql.should eq(expected_sql)
    # verify it executes
    stmt.query_all(SQLITE_DATABASE, as: {department_id: Int32, avg_salary: Float64})
  end

  it "partition_by" do
    stmt = Employees.select(
      Employees.department_id,
      Focus::SQLite.avg(Employees.salary).over(Focus::SQLite.partition_by(Employees.department_id)))
    expected_sql = formatted(<<-SQL)
      SELECT employees.department_id, AVG(employees.salary) OVER (PARTITION BY employees.department_id)
      FROM employees
    SQL
    stmt.to_sql.should eq(expected_sql)
    results = stmt.query_all(SQLITE_DATABASE, as: {department_id: Int32, avg_salary: Float64})
    results.find! { |result| result[:department_id] == 1 }[:avg_salary].to_f.should eq(75.0)
    results.find! { |result| result[:department_id] == 2 }[:avg_salary].to_f.should eq(150.0)
  end

  it "order_by" do
    stmt = Employees.select(
      Employees.name,
      Focus::SQLite.sum(Employees.salary).over(Focus::SQLite.order_by(Employees.name.asc))
    )
    expected_sql = formatted(<<-SQL)
      SELECT employees.name, SUM(employees.salary) OVER (ORDER BY employees.name ASC)
      FROM employees
    SQL
    stmt.to_sql.should eq(expected_sql)
    results = stmt.query_all(SQLITE_DATABASE, as: {String, Int32})
    results.should eq([
      {"marry", 50},
      {"penny", 150},
      {"tom", 350},
      {"vince", 450},
    ])
  end

  it "partition_by and order_by" do
    stmt = Employees.select(
      Employees.department_id,
      Employees.name,
      Focus::SQLite.sum(Employees.salary).over(
        Focus::SQLite.partition_by(Employees.department_id),
        Focus::SQLite.order_by(Employees.name.asc)
      )
    )
    expected_sql = formatted(<<-SQL)
      SELECT employees.department_id, employees.name, SUM(employees.salary) OVER (PARTITION BY employees.department_id ORDER BY employees.name ASC)
      FROM employees
    SQL
    stmt.to_sql.should eq(expected_sql)

    results = stmt.query_all(SQLITE_DATABASE, as: {Int32, String, Int32})
    results.find! { |result| result[0] == 1 && result[1] == "marry" }[2].should eq(50)
    results.find! { |result| result[0] == 1 && result[1] == "vince" }[2].should eq(150)
    results.find! { |result| result[0] == 2 && result[1] == "penny" }[2].should eq(100)
    results.find! { |result| result[0] == 2 && result[1] == "tom" }[2].should eq(300)
  end
end
