require "../pg_spec_helper"

describe "window functions" do
  it "allows window function with no arguments" do
    stmt = Employees.select(
      Employees.department_id,
      Focus::PG.avg(Employees.salary).over)
    expected_sql = formatted(<<-SQL)
        SELECT employees.department_id, AVG(employees.salary) OVER ()
        FROM employees
      SQL
    stmt.to_sql.should eq(expected_sql)
    # verify it executes
    stmt.query_all(PG_DATABASE, as: {department_id: Int32, avg_salary: PG::Numeric})
  end

  it "partition_by" do
    stmt = Employees.select(
      Employees.department_id,
      Focus::PG.avg(Employees.salary).over(Focus::PG.partition_by(Employees.department_id)))
      .distinct(Employees.department_id)
    expected_sql = formatted(<<-SQL)
      SELECT DISTINCT ON (employees.department_id) employees.department_id, AVG(employees.salary) OVER (PARTITION BY employees.department_id)
      FROM employees
    SQL
    stmt.to_sql.should eq(expected_sql)
    results = stmt.query_all(PG_DATABASE, as: {department_id: Int32, avg_salary: PG::Numeric})
    results.find! { |result| result[:department_id] == 1 }[:avg_salary].to_f.should eq(75.0)
    results.find! { |result| result[:department_id] == 2 }[:avg_salary].to_f.should eq(150.0)
  end

  it "order_by" do
    stmt = Employees.select(
      Employees.name,
      Focus::PG.sum(Employees.salary).over(Focus::PG.order_by(Employees.name.asc))
    )
    expected_sql = formatted(<<-SQL)
      SELECT employees.name, SUM(employees.salary) OVER (ORDER BY employees.name ASC)
      FROM employees
    SQL
    stmt.to_sql.should eq(expected_sql)
    results = stmt.query_all(PG_DATABASE, as: {String, PG::Numeric})
    # PG::Numeric -> Int32
    results = results.map { |result| {result[0], result[1].to_f.to_i} }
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
      Focus::PG.sum(Employees.salary).over(
        Focus::PG.partition_by(Employees.department_id),
        Focus::PG.order_by(Employees.name.asc)
      )
    )
    expected_sql = formatted(<<-SQL)
      SELECT employees.department_id, employees.name, SUM(employees.salary) OVER (PARTITION BY employees.department_id ORDER BY employees.name ASC)
      FROM employees
    SQL
    stmt.to_sql.should eq(expected_sql)

    results = stmt.query_all(PG_DATABASE, as: {Int32, String, PG::Numeric})
    # PG::Numeric -> Int32
    results = results.map { |result| {result[0], result[1], result[2].to_f.to_i} }
    results.find! { |result| result[0] == 1 && result[1] == "marry" }[2].should eq(50)
    results.find! { |result| result[0] == 1 && result[1] == "vince" }[2].should eq(150)
    results.find! { |result| result[0] == 2 && result[1] == "penny" }[2].should eq(100)
    results.find! { |result| result[0] == 2 && result[1] == "tom" }[2].should eq(300)
  end
end
