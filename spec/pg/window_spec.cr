require "../pg_spec_helper"

describe "window functions" do
  it "executes all shared window functions" do
    order = Focus::PG.order_by(Employees.name.asc)
    offset = Focus::IntLiteral(Int32).new(1)
    default = Focus::IntLiteral(Int32).new(0)
    stmt = Employees.select(
      Focus::PG.row_number.over(order),
      Focus::PG.rank.over(order),
      Focus::PG.dense_rank.over(order),
      Focus::PG.percent_rank.over(order),
      Focus::PG.cume_dist.over(order),
      Focus::PG.ntile(Focus::IntLiteral(Int32).new(2)).over(order),
      Focus::PG.lag(Employees.salary).over(order),
      Focus::PG.lag(Employees.salary, offset).over(order),
      Focus::PG.lag(Employees.salary, offset, default).over(order),
      Focus::PG.lead(Employees.salary).over(order),
      Focus::PG.lead(Employees.salary, offset).over(order),
      Focus::PG.lead(Employees.salary, offset, default).over(order),
      Focus::PG.first_value(Employees.salary).over(order),
      Focus::PG.last_value(Employees.salary).over(order),
      Focus::PG.nth_value(Employees.salary, offset).over(order)
    )

    # confirms support as it would raise an error otherwise
    stmt.query(PG_DATABASE).each { }
  end

  it "supports row_number" do
    stmt = Employees.select(
      Employees.name,
      Focus::PG.row_number.over(Focus::PG.order_by(Employees.name.asc))
    )
    expected_sql = formatted(<<-SQL)
      SELECT employees.name, ROW_NUMBER() OVER (ORDER BY employees.name ASC)
      FROM employees
      SQL
    stmt.to_sql.should eq(expected_sql)

    results = stmt.query_all(PG_DATABASE, as: {String, Int64})
    results.should eq([
      {"marry", 1_i64},
      {"penny", 2_i64},
      {"tom", 3_i64},
      {"vince", 4_i64},
    ])
  end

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

  it "supports ROWS, RANGE, and GROUPS window frames" do
    order = Focus::PG.order_by(Employees.name.asc)
    rows = Focus::PG.rows_between(Focus::PG.unbounded_preceding, Focus::PG.current_row)
    range = Focus::PG.range_between(Focus::PG.unbounded_preceding, Focus::PG.current_row)
    groups = Focus::PG.groups_between(Focus::PG.unbounded_preceding, Focus::PG.current_row)
    stmt = Employees.select(
      Employees.name,
      Focus::PG.sum(Employees.salary).over(order, rows),
      Focus::PG.sum(Employees.salary).over(order, range),
      Focus::PG.sum(Employees.salary).over(order, groups)
    )

    stmt.to_sql.should eq(formatted(<<-SQL))
      SELECT employees.name,
        SUM(employees.salary) OVER (ORDER BY employees.name ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW),
        SUM(employees.salary) OVER (ORDER BY employees.name ASC RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW),
        SUM(employees.salary) OVER (ORDER BY employees.name ASC GROUPS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
      FROM employees
      SQL
    results = stmt.query_all(PG_DATABASE, as: {String, PG::Numeric, PG::Numeric, PG::Numeric})
    results.map { |row| {row[1].to_f.to_i, row[2].to_f.to_i, row[3].to_f.to_i} }.should eq([
      {50, 50, 50},
      {150, 150, 150},
      {350, 350, 350},
      {450, 450, 450},
    ])
  end

  it "supports offset frame bounds" do
    frame = Focus::PG.rows_between(Focus::PG.preceding(1), Focus::PG.following(1))
    stmt = Employees.select(
      Employees.name,
      Focus::PG.sum(Employees.salary).over(Focus::PG.order_by(Employees.name.asc), frame)
    )

    stmt.to_sql.should eq(formatted(<<-SQL))
      SELECT employees.name, SUM(employees.salary) OVER (ORDER BY employees.name ASC ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING)
      FROM employees
      SQL
    results = stmt.query_all(PG_DATABASE, as: {String, PG::Numeric})
    results.map { |row| {row[0], row[1].to_f.to_i} }.should eq([
      {"marry", 150},
      {"penny", 350},
      {"tom", 400},
      {"vince", 300},
    ])
  end
end
