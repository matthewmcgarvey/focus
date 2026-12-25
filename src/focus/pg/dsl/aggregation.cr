# PostgreSQL aggregate functions beyond the core aggregate DSL.
module Focus::PG::Dsl::Aggregation
  # Collects expression values into an array, optionally with DISTINCT or FILTER.
  def array_agg(
    expr : T,
    distinct : Bool = false,
    filter : Focus::BoolExpression? = nil,
  ) : Focus::ArrayExpression(T) forall T
    {% raise "#{T} must inherit from Focus::Expression" unless T <= Focus::Expression %}
    Focus::ArrayExpression(T).new(AggregateExpression.new("ARRAY_AGG", expr, distinct, filter))
  end
end
