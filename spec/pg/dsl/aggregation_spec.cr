require "../../pg_spec_helper"

describe Focus::PG::Dsl::Aggregation do
  describe ".array_agg" do
    it "works" do
      query = Employees.select(Focus::PG.array_agg(Employees.id))

      query.to_sql.should eq("SELECT ARRAY_AGG(employees.id) FROM employees")
      result = query.query_one(PG_DATABASE, Array(Int32))
      result.should eq([1, 2, 3, 4])
    end

    it "supports DISTINCT and FILTER" do
      query = Employees.select(
        Focus::PG.array_agg(
          Employees.id,
          distinct: true,
          filter: Employees.salary.greater_than(Focus::PG.int64(60))
        )
      )

      query.to_sql.should eq("SELECT ARRAY_AGG(DISTINCT employees.id) FILTER (WHERE employees.salary > $1) FROM employees")
      result = query.query_one(PG_DATABASE, Array(Int32))
      result.should eq([1, 3, 4])
    end
  end
end
