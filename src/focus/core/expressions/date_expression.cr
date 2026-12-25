# A SQL date expression.
class Focus::DateExpression < Focus::Expression
  include Focus::ExpressionComparisons(Focus::DateExpression)

  getter inner : Focus::Expression?

  def initialize(@inner : Focus::Expression? = nil)
  end

  def add(interval : Focus::IntervalExpression) : Focus::TimestampExpression
    Focus::TimestampExpression.new(Focus::BinaryExpression.new(left: self, right: interval, operator: "+"))
  end

  def sub(interval : Focus::IntervalExpression) : Focus::TimestampExpression
    Focus::TimestampExpression.new(Focus::BinaryExpression.new(left: self, right: interval, operator: "-"))
  end

  def sub(rhs : Focus::DateExpression) : Focus::IntExpression(Int32)
    Focus::IntExpression(Int32).new(Focus::BinaryExpression.new(left: self, right: rhs, operator: "-"))
  end
end
