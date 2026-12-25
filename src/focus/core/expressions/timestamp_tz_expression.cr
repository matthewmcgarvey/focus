# A timestamp SQL expression with a time zone.
class Focus::TimestampTzExpression < Focus::Expression
  include Focus::ExpressionComparisons(Focus::TimestampTzExpression)

  getter inner : Focus::Expression?

  def initialize(@inner : Focus::Expression? = nil)
  end

  def add(interval : Focus::IntervalExpression) : Focus::TimestampTzExpression
    Focus::TimestampTzExpression.new(Focus::BinaryExpression.new(left: self, right: interval, operator: "+"))
  end

  def sub(interval : Focus::IntervalExpression) : Focus::TimestampTzExpression
    Focus::TimestampTzExpression.new(Focus::BinaryExpression.new(left: self, right: interval, operator: "-"))
  end

  def sub(rhs : Focus::TimestampTzExpression) : Focus::IntervalExpression
    Focus::IntervalExpression.new(Focus::BinaryExpression.new(left: self, right: rhs, operator: "-"))
  end
end
