class Focus::PG::TsvectorExpression < Focus::Expression
  getter inner : Focus::Expression

  def initialize(@inner : Focus::Expression)
  end

  def concat(rhs : Focus::PG::TsvectorExpression) : self
    expression = Focus::BinaryExpression.new(left: self, right: rhs, operator: "||")
    self.class.new(expression)
  end

  def setweight(weight : Focus::StringExpression) : self
    cast_weight = Focus::PG.cast(weight).as_type(%("char"))
    expression = Focus::FunctionExpression.new("setweight", [self, cast_weight] of Focus::Expression)
    self.class.new(expression)
  end

  def rank(query : Focus::PG::TsqueryExpression) : Focus::FloatExpression(Float32)
    Focus::PG.ts_rank(self, query)
  end

  def rank_cd(query : Focus::PG::TsqueryExpression) : Focus::FloatExpression(Float32)
    Focus::PG.ts_rank_cd(self, query)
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

  def conjunction(rhs : Focus::PG::TsqueryExpression) : self
    expression = Focus::BinaryExpression.new(left: self, right: rhs, operator: "&&")
    self.class.new(Focus::ComplexExpression.new(expression))
  end

  def disjunction(rhs : Focus::PG::TsqueryExpression) : self
    expression = Focus::BinaryExpression.new(left: self, right: rhs, operator: "||")
    self.class.new(Focus::ComplexExpression.new(expression))
  end

  def followed_by(rhs : Focus::PG::TsqueryExpression) : self
    expression = Focus::BinaryExpression.new(left: self, right: rhs, operator: "<->")
    self.class.new(Focus::ComplexExpression.new(expression))
  end

  def negate : self
    self.class.new(Focus::PrefixOperatorExpression.new("!!", Focus::ComplexExpression.new(self)))
  end

  def matches(vector : Focus::PG::TsvectorExpression) : Focus::BoolExpression
    expression = Focus::BinaryExpression.new(left: vector, right: self, operator: "@@")
    Focus::BoolExpression.new(Focus::ComplexExpression.new(expression))
  end

  def accept(visitor : Focus::SqlVisitor) : Nil
    {% @type %}
    inner.accept(visitor)
  end
end
