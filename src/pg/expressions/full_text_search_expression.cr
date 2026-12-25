class Focus::PG::TsvectorExpression < Focus::Expression
  getter inner : Focus::Expression

  def initialize(@inner : Focus::Expression)
  end

  def concat(rhs : Focus::PG::TsvectorExpression) : self
    expression = Focus::BinaryExpression.new(left: self, right: rhs, operator: "||")
    self.class.new(expression)
  end

  def matches(query : Focus::PG::TsqueryExpression) : Focus::BoolExpression
    expression = Focus::BinaryExpression.new(left: self, right: query, operator: "@@")
    Focus::BoolExpression.new(Focus::ComplexExpression.new(expression))
  end

  def accept(visitor : Focus::SqlVisitor) : Nil
    {% @type %}
    inner.accept(visitor)
  end
end

class Focus::PG::TsqueryExpression < Focus::Expression
  getter inner : Focus::Expression

  def initialize(@inner : Focus::Expression)
  end

  def accept(visitor : Focus::SqlVisitor) : Nil
    {% @type %}
    inner.accept(visitor)
  end
end
