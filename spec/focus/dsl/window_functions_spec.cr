require "../../spec_helper"

module TestWindowFunctions
  extend Focus::Dsl::WindowFunctions
end

private def expression_sql(expression : Focus::Expression) : String
  visitor = Focus::SqlFormatter.new
  expression.accept(visitor)
  visitor.to_sql
end

describe Focus::Dsl::WindowFunctions do
  it "generates ranking window functions" do
    expression_sql(TestWindowFunctions.row_number.over).should eq("ROW_NUMBER() OVER ()")
    expression_sql(TestWindowFunctions.rank.over).should eq("RANK() OVER ()")
    expression_sql(TestWindowFunctions.dense_rank.over).should eq("DENSE_RANK() OVER ()")
    expression_sql(TestWindowFunctions.percent_rank.over).should eq("PERCENT_RANK() OVER ()")
    expression_sql(TestWindowFunctions.cume_dist.over).should eq("CUME_DIST() OVER ()")

    buckets = Focus::IntLiteral(Int32).new(4)
    expression_sql(TestWindowFunctions.ntile(buckets).over).should eq("NTILE(?) OVER ()")
  end

  it "generates value window functions" do
    value = Focus::IntColumn(Int32).new("value")
    offset = Focus::IntLiteral(Int32).new(2)
    default = Focus::IntLiteral(Int32).new(0)

    expression_sql(TestWindowFunctions.lag(value).over).should eq("LAG(value) OVER ()")
    expression_sql(TestWindowFunctions.lag(value, offset).over).should eq("LAG(value, ?) OVER ()")
    expression_sql(TestWindowFunctions.lag(value, offset, default).over).should eq("LAG(value, ?, ?) OVER ()")
    expression_sql(TestWindowFunctions.lead(value).over).should eq("LEAD(value) OVER ()")
    expression_sql(TestWindowFunctions.lead(value, offset).over).should eq("LEAD(value, ?) OVER ()")
    expression_sql(TestWindowFunctions.lead(value, offset, default).over).should eq("LEAD(value, ?, ?) OVER ()")
    expression_sql(TestWindowFunctions.first_value(value).over).should eq("FIRST_VALUE(value) OVER ()")
    expression_sql(TestWindowFunctions.last_value(value).over).should eq("LAST_VALUE(value) OVER ()")
    expression_sql(TestWindowFunctions.nth_value(value, offset).over).should eq("NTH_VALUE(value, ?) OVER ()")
  end
end
