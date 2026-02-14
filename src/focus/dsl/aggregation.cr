module Focus::Dsl::Aggregation
  def count(expr : Focus::Expression? = nil) : IntWindowExpression(Int32)
    arg = expr || Focus::WildcardExpression.new
    agg = AggregateExpression.new("COUNT", arg)
    IntWindowExpression(Int32).new(agg)
  end

  def sum(expr : Focus::Expression) : IntWindowExpression(Int32)
    agg = AggregateExpression.new("SUM", expr)
    IntWindowExpression(Int32).new(agg)
  end

  def avg(expr : Focus::Expression) : FloatWindowExpression(Float64)
    agg = AggregateExpression.new("AVG", expr)
    FloatWindowExpression(Float64).new(agg)
  end

  def min(expr : Focus::Expression) : AggregateExpression
    AggregateExpression.new("MIN", expr)
  end

  def max(expr : Focus::Expression) : AggregateExpression
    AggregateExpression.new("MAX", expr)
  end
end
