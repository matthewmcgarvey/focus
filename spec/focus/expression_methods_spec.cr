require "../spec_helper"

describe "typed expression methods" do
  it "keeps comparisons type-specific" do
    sql, arguments = rendered_expression(
      Focus::StringLiteral.new("b").greater_than(Focus::StringLiteral.new("a"))
    )

    sql.should eq("(? > ?)")
    arguments.should eq(["b", "a"])
  end

  it "supports typed numeric arithmetic" do
    integer_expression : Focus::IntExpression(Int32) = Focus::IntLiteral(Int32).new(8).mod(Focus::IntLiteral(Int32).new(3))
    integer_sql, integer_arguments = rendered_expression(integer_expression)
    integer_sql.should eq("? % ?")
    integer_arguments.should eq([8, 3])

    float_expression : Focus::FloatExpression(Float64) = Focus::FloatLiteral(Float64).new(4.5).div(Focus::IntLiteral(Int32).new(2))
    float_sql, float_arguments = rendered_expression(float_expression)
    float_sql.should eq("? / ?")
    float_arguments.should eq([4.5, 2])
  end

  it "builds a typed between expression" do
    expression = Focus::FloatLiteral(Float64).new(3.0).between(
      Focus::FloatLiteral(Float64).new(1.0),
      Focus::FloatLiteral(Float64).new(5.0)
    )
    sql, arguments = rendered_expression(expression)

    sql.should eq("? BETWEEN ? AND ?")
    arguments.should eq([3.0, 1.0, 5.0])
  end
end

private def rendered_expression(expression : Focus::Expression) : Tuple(String, Array(DB::Any))
  formatter = Focus::SqlFormatter.new
  expression.accept(formatter)
  {formatter.to_sql, formatter.parameters}
end
