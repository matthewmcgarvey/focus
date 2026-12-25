# A boolean SQL expression.
class Focus::BoolExpression < Focus::Expression
  include Focus::ExpressionEquality(Focus::BoolExpression)

  getter inner : Focus::Expression?

  def initialize(@inner : Focus::Expression? = nil)
  end

  def and(rhs : Focus::BoolExpression) : Focus::BoolExpression
    binary_op("AND", rhs)
  end

  def or(rhs : Focus::BoolExpression) : Focus::BoolExpression
    binary_op("OR", rhs)
  end

  # ameba:disable Naming/PredicateName
  def is_true : Focus::BoolExpression
    expression = Focus::PostfixOperatorExpression.new(self, "IS TRUE")
    Focus::BoolExpression.new(expression)
  end

  # ameba:disable Naming/PredicateName
  def is_not_true : Focus::BoolExpression
    expression = Focus::PostfixOperatorExpression.new(self, "IS NOT TRUE")
    Focus::BoolExpression.new(expression)
  end

  # ameba:disable Naming/PredicateName
  def is_false : Focus::BoolExpression
    expression = Focus::PostfixOperatorExpression.new(self, "IS FALSE")
    Focus::BoolExpression.new(expression)
  end

  # ameba:disable Naming/PredicateName
  def is_not_false : Focus::BoolExpression
    expression = Focus::PostfixOperatorExpression.new(self, "IS NOT FALSE")
    Focus::BoolExpression.new(expression)
  end

  # ameba:disable Naming/PredicateName
  def is_unknown : Focus::BoolExpression
    expression = Focus::PostfixOperatorExpression.new(self, "IS UNKNOWN")
    Focus::BoolExpression.new(expression)
  end

  # ameba:disable Naming/PredicateName
  def is_not_unknown : Focus::BoolExpression
    expression = Focus::PostfixOperatorExpression.new(self, "IS NOT UNKNOWN")
    Focus::BoolExpression.new(expression)
  end
end
