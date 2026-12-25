# A SQL interval expression.
class Focus::IntervalExpression < Focus::Expression
  include Focus::ExpressionComparisons(Focus::IntervalExpression)

  getter inner : Focus::Expression?

  def initialize(@inner : Focus::Expression? = nil)
  end

  def add(rhs : Focus::IntervalExpression) : Focus::IntervalExpression
    Focus::IntervalExpression.new(Focus::BinaryExpression.new(left: self, right: rhs, operator: "+"))
  end

  def sub(rhs : Focus::IntervalExpression) : Focus::IntervalExpression
    Focus::IntervalExpression.new(Focus::BinaryExpression.new(left: self, right: rhs, operator: "-"))
  end
end
