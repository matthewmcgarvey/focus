# An SQLite JSON extraction whose SQL value may have any SQLite scalar type.
class Focus::SQLite::JsonValueExpression < Focus::Expression
  include Focus::ExpressionComparisons(Focus::Expression)

  getter inner : Focus::Expression

  def initialize(@inner : Focus::Expression)
  end

  def accept(visitor : Focus::SqlVisitor) : Nil
    inner.accept(visitor)
  end
end
