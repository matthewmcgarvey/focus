require "../../spec_helper"

module TestAggregation
  extend Focus::Dsl::Aggregation
end

describe Focus::Dsl::Aggregation do
  it "formats distinct and filtered aggregates with bound parameters" do
    id = Focus::IntColumn(Int32).new("id", "employees")
    salary = Focus::IntColumn(Int32).new("salary", "employees")
    condition = salary.greater_than(Focus::IntLiteral(Int32).new(60))

    expression = TestAggregation.count(id, distinct: true, filter: condition)
    formatter = Focus::SqlFormatter.new
    expression.accept(formatter)

    formatter.to_sql.should eq("COUNT(DISTINCT employees.id) FILTER (WHERE employees.salary > ?)")
    formatter.parameters.should eq([60])
  end

  it "supports FILTER for each aggregate helper" do
    salary = Focus::IntColumn(Int32).new("salary")
    condition = salary.greater_than(Focus::IntLiteral(Int32).new(60))

    expressions = [
      TestAggregation.count(filter: condition),
      TestAggregation.sum(salary, distinct: true, filter: condition),
      TestAggregation.avg(salary, filter: condition),
      TestAggregation.min(salary, filter: condition),
      TestAggregation.max(salary, distinct: true, filter: condition),
    ] of Focus::Expression

    expressions.map do |expression|
      formatter = Focus::SqlFormatter.new
      expression.accept(formatter)
      formatter.to_sql
    end.should eq([
      "COUNT(*) FILTER (WHERE salary > ?)",
      "SUM(DISTINCT salary) FILTER (WHERE salary > ?)",
      "AVG(salary) FILTER (WHERE salary > ?)",
      "MIN(salary) FILTER (WHERE salary > ?)",
      "MAX(DISTINCT salary) FILTER (WHERE salary > ?)",
    ])
  end

  it "rejects DISTINCT with a wildcard argument" do
    expect_raises(ArgumentError, "DISTINCT cannot be used with a wildcard aggregate argument") do
      TestAggregation.count(distinct: true)
    end
  end
end
