# An opaque SQLite JSONB document, which is stored and returned as a BLOB.
class Focus::SQLite::JsonbExpression < Focus::Expression
  include Focus::ExpressionComparisons(Focus::Expression)

  getter inner : Focus::Expression

  def initialize(@inner : Focus::Expression)
  end

  def accept(visitor : Focus::SqlVisitor) : Nil
    inner.accept(visitor)
  end
end
