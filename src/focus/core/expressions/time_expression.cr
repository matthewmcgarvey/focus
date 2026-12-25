# A SQL time-of-day expression.
class Focus::TimeExpression < Focus::Expression
  include Focus::ExpressionComparisons(Focus::TimeExpression)

  getter inner : Focus::Expression?

  def initialize(@inner : Focus::Expression? = nil)
  end

  def sub(rhs : Focus::TimeExpression) : Focus::IntervalExpression
    Focus::IntervalExpression.new(Focus::BinaryExpression.new(left: self, right: rhs, operator: "-"))
  end
end
