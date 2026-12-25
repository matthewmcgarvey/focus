require "../sqlite_spec_helper"

describe "window functions" do
  it "executes all shared window functions" do
    order = Focus::SQLite.order_by(Employees.name.asc)
    offset = Focus::IntLiteral(Int32).new(1)
    default = Focus::IntLiteral(Int32).new(0)
    stmt = Employees.select(
      Focus::SQLite.row_number.over(order),
      Focus::SQLite.rank.over(order),
      Focus::SQLite.dense_rank.over(order),
      Focus::SQLite.percent_rank.over(order),
      Focus::SQLite.cume_dist.over(order),
      Focus::SQLite.ntile(Focus::IntLiteral(Int32).new(2)).over(order),
      Focus::SQLite.lag(Employees.salary).over(order),
      Focus::SQLite.lag(Employees.salary, offset).over(order),
      Focus::SQLite.lag(Employees.salary, offset, default).over(order),
      Focus::SQLite.lead(Employees.salary).over(order),
      Focus::SQLite.lead(Employees.salary, offset).over(order),
      Focus::SQLite.lead(Employees.salary, offset, default).over(order),
      Focus::SQLite.first_value(Employees.salary).over(order),
      Focus::SQLite.last_value(Employees.salary).over(order),
      Focus::SQLite.nth_value(Employees.salary, offset).over(order)
    )

    # confirms support as it would raise an error otherwise
    stmt.query(SQLITE_DATABASE).each { }
  end

  it "supports shared ranking and value functions" do
    order = Focus::SQLite.order_by(Employees.name.asc)
    stmt = Employees.select(
      Employees.name,
      Focus::SQLite.row_number.over(order),
      Focus::SQLite.lag(Employees.name).over(order)
    )
    expected_sql = formatted(<<-SQL)
      SELECT employees.name, ROW_NUMBER() OVER (ORDER BY employees.name ASC), LAG(employees.name) OVER (ORDER BY employees.name ASC)
      FROM employees
      SQL
    stmt.to_sql.should eq(expected_sql)

    results = stmt.query_all(SQLITE_DATABASE, as: {String, Int64, String?})
    results.should eq([
      {"marry", 1_i64, nil},
      {"penny", 2_i64, "marry"},
      {"tom", 3_i64, "penny"},
      {"vince", 4_i64, "tom"},
    ])
  end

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

  it "supports ROWS, RANGE, and GROUPS window frames" do
    order = Focus::SQLite.order_by(Employees.name.asc)
    rows = Focus::SQLite.rows_between(Focus::SQLite.unbounded_preceding, Focus::SQLite.current_row)
    range = Focus::SQLite.range_between(Focus::SQLite.unbounded_preceding, Focus::SQLite.current_row)
    groups = Focus::SQLite.groups_between(Focus::SQLite.unbounded_preceding, Focus::SQLite.current_row)
    stmt = Employees.select(
      Employees.name,
      Focus::SQLite.sum(Employees.salary).over(order, rows),
      Focus::SQLite.sum(Employees.salary).over(order, range),
      Focus::SQLite.sum(Employees.salary).over(order, groups)
    )

    stmt.to_sql.should eq(formatted(<<-SQL))
      SELECT employees.name,
        SUM(employees.salary) OVER (ORDER BY employees.name ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW),
        SUM(employees.salary) OVER (ORDER BY employees.name ASC RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW),
        SUM(employees.salary) OVER (ORDER BY employees.name ASC GROUPS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
      FROM employees
      SQL
    results = stmt.query_all(SQLITE_DATABASE, as: {String, Int32, Int32, Int32})
    results.map { |row| {row[1], row[2], row[3]} }.should eq([
      {50, 50, 50},
      {150, 150, 150},
      {350, 350, 350},
      {450, 450, 450},
    ])
  end

  it "supports offset frame bounds" do
    frame = Focus::SQLite.rows_between(Focus::SQLite.preceding(1), Focus::SQLite.following(1))
    stmt = Employees.select(
      Employees.name,
      Focus::SQLite.sum(Employees.salary).over(Focus::SQLite.order_by(Employees.name.asc), frame)
    )

    stmt.to_sql.should eq(formatted(<<-SQL))
      SELECT employees.name, SUM(employees.salary) OVER (ORDER BY employees.name ASC ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING)
      FROM employees
      SQL
    results = stmt.query_all(SQLITE_DATABASE, as: {String, Int32})
    results.should eq([
      {"marry", 150},
      {"penny", 350},
      {"tom", 400},
      {"vince", 300},
    ])
  end
end
