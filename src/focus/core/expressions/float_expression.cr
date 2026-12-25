# A floating-point SQL expression with the given Crystal type.
class Focus::FloatExpression(FLOAT_TYPE) < Focus::NumericExpression
  include Focus::ExpressionComparisons(Focus::FloatExpression(FLOAT_TYPE))
  include Focus::NumericOperations(Focus::FloatExpression(FLOAT_TYPE), Focus::NumericExpression)

  def self.new_float_func(func_name : String, *expressions : Focus::Expression) : FloatExpression(FLOAT_TYPE)
    func = Focus::FunctionExpression.new(func_name, expressions.to_a.map(&.as(Focus::Expression)))
    Focus::FloatExpression(FLOAT_TYPE).new(func)
  end

  getter inner : Focus::Expression?

  def initialize(@inner : Focus::Expression? = nil)
  end
end
