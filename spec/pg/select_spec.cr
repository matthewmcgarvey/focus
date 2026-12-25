require "../pg_spec_helper"

class Employee
  include DB::Serializable

  property id : Int32
  property name : String
  property job : String
  property manager_id : Int32?
  property hire_date : Time
  property salary : Int64
  property department_id : Int32
  property? is_remote : Bool
  property skills : Array(String)?
end

class Department
  include DB::Serializable

  property id : Int32
  property name : String
  property location : String
  @[DB::Field(key: "mixedCase")]
  property mixed_case : String?
end

describe "PG Select" do
  it "passes sql and arguments to database" do
    stmt1 = Departments.select(Departments.id)
    sql1, args1 = stmt1.to_sql_with_args
    result1 = PG_DATABASE.query_all(sql1, args: args1, as: Int32)
    result1.should eq([1, 2])

    stm2 = Employees.select(Focus::PG.count(Employees.id)).where(Employees.salary.greater_than(Focus::PG.int64(60)))
    sql2, args2 = stm2.to_sql_with_args
    result2 = PG_DATABASE.query_one(sql2, args: args2, as: Int64)
    result2.should eq(3)
  end

  it "supports distinct and filtered aggregates" do
    query = Employees.select(
      Focus::PG.count(
        Employees.department_id,
        distinct: true,
        filter: Employees.salary.greater_than(Focus::PG.int64(60))
      )
    )

    query.to_sql.should eq("SELECT COUNT(DISTINCT employees.department_id) FILTER (WHERE employees.salary > $1) FROM employees")
    query.query_one(PG_DATABASE, as: Int64).should eq(2_i64)
  end

  it "query_all returns all matching rows" do
    stmt1 = Employees.select(Employees.id, Employees.name)
    result1 = stmt1.query_all(PG_DATABASE, as: {id: Int32, name: String})
    result1.should eq([
      {id: 1, name: "vince"},
      {id: 2, name: "marry"},
      {id: 3, name: "tom"},
      {id: 4, name: "penny"},
    ])

    stmt2 = Departments.select(Departments.name, Departments.location)
    result2 = stmt2.query_all(PG_DATABASE, as: {String, String})
    result2.should eq([
      {"tech", "Guangzhou"},
      {"finance", "Beijing"},
    ])

    stmt3 = Employees.select.order_by(Employees.id.asc).limit(2)
    result3 = stmt3.query_all(PG_DATABASE, as: Employee)
    result3.map(&.name).should eq(["vince", "marry"])
  end

  it "query_one returns single row" do
    stmt1 = Employees.select(Employees.name).where(Employees.id.eq(Focus::PG.int32(2)))
    result1 = stmt1.query_one(PG_DATABASE, as: String)
    result1.should eq("marry")

    stmt2 = Departments.select.where(Departments.id.eq(Focus::PG.int32(1)))
    result2 = stmt2.query_one(PG_DATABASE, as: Department)
    result2.name.should eq("tech")

    stmt3 = Employees.select(Employees.id, Employees.name).where(Employees.id.eq(Focus::PG.int32(3)))
    result3 = stmt3.query_one(PG_DATABASE, as: {id: Int32, name: String})
    result3.should eq({id: 3, name: "tom"})

    stmt4 = Departments.select(Departments.name, Departments.location).where(Departments.id.eq(Focus::PG.int32(2)))
    result4 = stmt4.query_one(PG_DATABASE, as: {String, String})
    result4.should eq({"finance", "Beijing"})
  end

  it "query_one? returns nil when no rows match" do
    stmt1 = Employees.select(Employees.name).where(Employees.id.eq(Focus::PG.int32(5)))
    result1 = stmt1.query_one?(PG_DATABASE, as: String)
    result1.should be_nil

    stmt2 = Departments.select.where(Departments.id.eq(Focus::PG.int32(3)))
    result2 = stmt2.query_one?(PG_DATABASE, as: Department)
    result2.should be_nil

    stmt3 = Employees.select(Employees.id, Employees.name).where(Employees.id.eq(Focus::PG.int32(6)))
    result3 = stmt3.query_one?(PG_DATABASE, as: {id: Int32, name: String})
    result3.should be_nil

    stmt4 = Departments.select(Departments.name, Departments.location).where(Departments.id.eq(Focus::PG.int32(4)))
    result4 = stmt4.query_one?(PG_DATABASE, as: {String, String})
    result4.should be_nil

    stmt5 = Employees.select(Employees.name).where(Employees.id.eq(Focus::PG.int32(2)))
    stmt5.query_one?(PG_DATABASE, as: String).should eq("marry")
    stmt5.query_one?(PG_DATABASE, as: {name: String}).should eq({name: "marry"})

    stmt6 = Employees.select(Employees.id, Employees.name).where(Employees.id.eq(Focus::PG.int32(2)))
    stmt6.query_one?(PG_DATABASE, as: {Int32, String}).should eq({2, "marry"})
  end

  it "selects distinct values" do
    stmt = Employees.select(Employees.department_id)
      .distinct
      .order_by(Employees.department_id.asc)
    stmt.to_sql.should eq("SELECT DISTINCT employees.department_id FROM employees ORDER BY employees.department_id ASC")
    dept_ids = stmt.query_all(PG_DATABASE, Int32)

    dept_ids.should eq([1, 2])
  end

  it "selects distinct on" do
    stmt = Employees.select(Employees.department_id, Employees.name)
      .distinct(Employees.department_id)
      .order_by(Employees.department_id.asc, Employees.id.asc)

    expected_sql = formatted(<<-SQL)
      SELECT DISTINCT ON (employees.department_id) employees.department_id, employees.name
      FROM employees
      ORDER BY employees.department_id ASC, employees.id ASC
      SQL
    stmt.to_sql.should eq(expected_sql)

    result = stmt.query_all(PG_DATABASE, as: {Int32, String})
    result.should eq([{1, "vince"}, {2, "tom"}])
  end

  it "cross joins tables" do
    stmt = Focus::PG.select.from(
      Employees.cross_join(Departments)
    )

    stmt.to_sql.should eq("SELECT * FROM employees CROSS JOIN departments")

    count_query = Focus::PG.select(Focus::PG.count).from(Employees.cross_join(Departments))
    count_query.query_one(PG_DATABASE, as: Int64).should eq(8_i64)
  end

  it "inner joins tables" do
    stmt = Focus::PG.select.from(
      Employees.inner_join(Departments, on: Employees.department_id.eq(Departments.id))
    )

    stmt.to_sql.should eq("SELECT * FROM employees INNER JOIN departments ON employees.department_id = departments.id")
  end

  it "left joins tables" do
    stmt = Focus::PG.select.from(
      Employees.left_join(Departments, on: Employees.department_id.eq(Departments.id))
    )

    stmt.to_sql.should eq("SELECT * FROM employees LEFT JOIN departments ON employees.department_id = departments.id")
  end

  it "right joins tables" do
    stmt = Focus::PG.select.from(
      Employees.right_join(Departments, on: Employees.department_id.eq(Departments.id))
    )

    stmt.to_sql.should eq("SELECT * FROM employees RIGHT JOIN departments ON employees.department_id = departments.id")
  end

  it "supports full outer joins and joins using shared columns" do
    full_join = Employees.full_join(Departments, on: Employees.department_id.eq(Departments.id))
    full_join_query = Focus::PG.select(Focus::PG.count).from(full_join)
    full_join_query.to_sql.should eq("SELECT COUNT(*) FROM employees FULL OUTER JOIN departments ON employees.department_id = departments.id")
    full_join_query.query_one(PG_DATABASE, as: Int64).should eq(4_i64)

    inner_using = Employees.join_using(Departments, Employees.id)
    Focus::PG.select.from(inner_using).to_sql.should eq("SELECT * FROM employees INNER JOIN departments USING (id)")
    Focus::PG.select(Focus::PG.count).from(inner_using)
      .query_one(PG_DATABASE, as: Int64).should eq(2_i64)

    left_using = Employees.left_join_using(Departments, Employees.id)
    Focus::PG.select.from(left_using).to_sql.should eq("SELECT * FROM employees LEFT JOIN departments USING (id)")

    right_using = Employees.right_join_using(Departments, Employees.id)
    Focus::PG.select.from(right_using).to_sql.should eq("SELECT * FROM employees RIGHT JOIN departments USING (id)")

    full_using = Employees.full_join_using(Departments, Employees.id)
    full_using_query = Focus::PG.select(Focus::PG.count).from(full_using)
    full_using_query.to_sql.should eq("SELECT COUNT(*) FROM employees FULL OUTER JOIN departments USING (id)")
    full_using_query.query_one(PG_DATABASE, as: Int64).should eq(4_i64)
  end

  it "uses subselect in where clause" do
    subquery = Employees.select(Employees.department_id).where(Employees.salary.greater_than(Focus::PG.int64(90)))

    departments = Departments.select
      .where(Departments.id.in_list(subquery))
      .order_by(Departments.id.asc)

    expected_sql = formatted(<<-SQL)
      SELECT * FROM departments WHERE departments.id IN
      (SELECT employees.department_id FROM employees WHERE employees.salary > $1)
      ORDER BY departments.id ASC
      SQL
    departments.to_sql.should eq(expected_sql)
  end

  it "uses table alias" do
    aliased_table = Employees.aliased("e")
    sql = Focus::PG.select(aliased_table.name)
      .from(aliased_table)
      .where(aliased_table.salary.greater_than(Focus::PG.int64(80)))
      .order_by(aliased_table.id.asc)

    expected_sql = formatted(<<-SQL)
      SELECT e.name FROM employees e
      WHERE e.salary > $1
      ORDER BY e.id ASC
      SQL
    sql.to_sql.should eq(expected_sql)
  end

  it "uses subselect in from clause" do
    employee_count_col = Focus::IntColumn(Int32).new("employee_count")
    subquery = Employees.select(Employees.department_id, Focus::PG.count(Employees.id).aliased("employee_count"))
      .group_by(Employees.department_id)
      .having(employee_count_col.greater_than(Focus::PG.int32(1)))
      .aliased("dept_counts")

    query = Focus::PG.select.from(subquery).order_by(employee_count_col.from(subquery).desc)

    expected_sql = formatted(<<-SQL)
      SELECT * FROM
      (SELECT employees.department_id, COUNT(employees.id) AS employee_count
        FROM employees
        GROUP BY employees.department_id
        HAVING employee_count > $1) dept_counts
      ORDER BY dept_counts.employee_count DESC
      SQL
    query.to_sql.should eq(expected_sql)
  end

  it "query with all table columns" do
    query = Departments.select(Departments.columns)
    names = [] of String
    PG_DATABASE.query_all(query.to_sql) do |result|
      result.read(Int32)
      names << result.read(String)
    end

    names.should eq(["tech", "finance"])
  end

  it "handles casts" do
    result = Employees.select(Employees.name)
      .where(Employees.id.eq(Focus::PG.cast(Focus::PG.string("1")).as_integer))
      .query_one(PG_DATABASE, String)
    result.should eq("vince")
  end

  it "generates FOR UPDATE clause" do
    stmt = Employees.select.for(:update)
    stmt.to_sql.should eq("SELECT * FROM employees FOR UPDATE")
    stmt.query_all(PG_DATABASE, as: Employee).size.should eq(4)
  end

  it "generates FOR SHARE clause" do
    stmt = Employees.select.for(:share)
    stmt.to_sql.should eq("SELECT * FROM employees FOR SHARE")
    stmt.query_all(PG_DATABASE, as: Employee).size.should eq(4)
  end

  it "generates FOR UPDATE NOWAIT clause" do
    stmt = Employees.select.for(:update, :nowait)
    stmt.to_sql.should eq("SELECT * FROM employees FOR UPDATE NOWAIT")
    stmt.query_all(PG_DATABASE, as: Employee).size.should eq(4)
  end

  it "generates FOR UPDATE SKIP LOCKED clause" do
    stmt = Employees.select.for(:update, :skip_locked)
    stmt.to_sql.should eq("SELECT * FROM employees FOR UPDATE SKIP LOCKED")
    stmt.query_all(PG_DATABASE, as: Employee).size.should eq(4)
  end

  it "generates FOR UPDATE OF table clause" do
    stmt = Employees.select.for(:update, of: [Employees])
    stmt.to_sql.should eq("SELECT * FROM employees FOR UPDATE OF employees")
    stmt.query_all(PG_DATABASE, as: Employee).size.should eq(4)
  end

  it "generates FOR UPDATE OF multiple tables clause" do
    stmt = Employees.join(Departments, on: Departments.id.eq(Employees.department_id)).select(Employees.name).for(:update, of: [Employees, Departments])
    stmt.to_sql.should eq("SELECT employees.name FROM employees INNER JOIN departments ON departments.id = employees.department_id FOR UPDATE OF employees, departments")
    stmt.query_all(PG_DATABASE, as: String).size.should eq(4)
  end

  it "handles &&/|| grouping properly" do
    stmt = Focus::PG.sql do
      Focus::PG.select(bool(false).and(bool(false).or(bool(true))))
    end
    stmt.to_sql.should eq("SELECT $1 AND ($2 OR $3)")
    stmt.query_one(PG_DATABASE, as: Bool).should be_false
  end
end
