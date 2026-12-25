# A timestamp SQL expression without a time zone.
class Focus::TimestampExpression < Focus::Expression
  include Focus::ExpressionComparisons(Focus::TimestampExpression)

  getter inner : Focus::Expression?

  def initialize(@inner : Focus::Expression? = nil)
  end

  def add(interval : Focus::IntervalExpression) : Focus::TimestampExpression
    Focus::TimestampExpression.new(Focus::BinaryExpression.new(left: self, right: interval, operator: "+"))
  end

  def sub(interval : Focus::IntervalExpression) : Focus::TimestampExpression
    Focus::TimestampExpression.new(Focus::BinaryExpression.new(left: self, right: interval, operator: "-"))
  end

  def sub(rhs : Focus::TimestampExpression) : Focus::IntervalExpression
    Focus::IntervalExpression.new(Focus::BinaryExpression.new(left: self, right: rhs, operator: "-"))
  end
end
