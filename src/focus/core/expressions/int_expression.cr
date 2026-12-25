# An integer SQL expression with the given Crystal type.
class Focus::IntExpression(INT_TYPE) < Focus::NumericExpression
  include Focus::ExpressionComparisons(Focus::IntExpression(INT_TYPE))
  include Focus::NumericOperations(Focus::IntExpression(INT_TYPE), Focus::IntExpression(INT_TYPE))

  def self.new_int_func(func_name : String, *expressions : Focus::Expression) : IntExpression(INT_TYPE)
    func = Focus::FunctionExpression.new(func_name, expressions.to_a.map(&.as(Focus::Expression)))
    Focus::IntExpression(INT_TYPE).new(func)
  end

  getter inner : Focus::Expression?

  def initialize(@inner : Focus::Expression? = nil)
  end

  def bit_and(rhs : Focus::IntExpression(INT_TYPE)) : Focus::IntExpression(INT_TYPE)
    new_int_expr(Focus::BinaryExpression.new(self, rhs, "&"))
  end

  def bit_or(rhs : Focus::IntExpression(INT_TYPE)) : Focus::IntExpression(INT_TYPE)
    new_int_expr(Focus::BinaryExpression.new(self, rhs, "|"))
  end

  def bit_xor(rhs : Focus::IntExpression(INT_TYPE)) : Focus::IntExpression(INT_TYPE)
    new_int_expr(Focus::BinaryExpression.new(self, rhs, "#"))
  end

  def bit_shift_left(rhs : Focus::IntExpression(INT_TYPE)) : Focus::IntExpression(INT_TYPE)
    new_int_expr(Focus::BinaryExpression.new(self, rhs, "<<"))
  end

  def bit_shift_right(rhs : Focus::IntExpression(INT_TYPE)) : Focus::IntExpression(INT_TYPE)
    new_int_expr(Focus::BinaryExpression.new(self, rhs, ">>"))
  end

  private def new_int_expr(expr : Focus::Expression) : Focus::IntExpression(INT_TYPE)
    Focus::IntExpression(INT_TYPE).new(expr)
  end
end
