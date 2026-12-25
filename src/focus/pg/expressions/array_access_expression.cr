class Focus::PG::ArrayAccessExpression < Focus::Expression
  getter array : Focus::Expression
  getter index : Focus::IntExpression(Int32)

  def initialize(@array : Focus::Expression, @index : Focus::IntExpression(Int32))
  end
end

class Focus::ArrayExpression(T)
  # PostgreSQL array indexes are 1-based
  def at(index : Focus::IntExpression(Int32)) : T
    T.new(Focus::PG::ArrayAccessExpression.new(self, index))
  end
end
