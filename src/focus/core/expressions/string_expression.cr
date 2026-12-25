# A string SQL expression.
class Focus::StringExpression < Focus::Expression
  include Focus::ExpressionComparisons(Focus::StringExpression)

  def self.new_string_func(func_name : String, *expressions : Focus::Expression) : StringExpression
    func = Focus::FunctionExpression.new(func_name, expressions.to_a.map(&.as(Focus::Expression)))
    Focus::StringExpression.new(func)
  end

  getter inner : Focus::Expression?

  def initialize(@inner : Focus::Expression? = nil)
  end

  # arg type is Focus::Expression because the database will automatically cast the types to string
  # which allows `SELECT 'Price: $' || 100 AS product_price;`
  def concat(rhs : Focus::Expression) : Focus::StringExpression
    expression = Focus::BinaryExpression.new(left: self, right: rhs, operator: "||")
    Focus::StringExpression.new(expression)
  end

  def like(pattern : Focus::StringExpression) : Focus::BoolExpression
    binary_op("LIKE", pattern)
  end

  def not_like(pattern : Focus::StringExpression) : Focus::BoolExpression
    binary_op("NOT LIKE", pattern)
  end
end
