module Focus::Dsl::Aggregation
  def count(
    expr : Focus::Expression? = nil,
    distinct : Bool = false,
    filter : Focus::BoolExpression? = nil,
  ) : IntWindowExpression(Int32)
    arg = expr || Focus::WildcardExpression.new
    agg = AggregateExpression.new("COUNT", arg, distinct, filter)
    IntWindowExpression(Int32).new(agg)
  end

  def sum(
    expr : Focus::Expression,
    distinct : Bool = false,
    filter : Focus::BoolExpression? = nil,
  ) : IntWindowExpression(Int32)
    agg = AggregateExpression.new("SUM", expr, distinct, filter)
    IntWindowExpression(Int32).new(agg)
  end

  def avg(
    expr : Focus::Expression,
    distinct : Bool = false,
    filter : Focus::BoolExpression? = nil,
  ) : FloatWindowExpression(Float64)
    agg = AggregateExpression.new("AVG", expr, distinct, filter)
    FloatWindowExpression(Float64).new(agg)
  end

  def min(
    expr : Focus::Expression,
    distinct : Bool = false,
    filter : Focus::BoolExpression? = nil,
  ) : AggregateExpression
    AggregateExpression.new("MIN", expr, distinct, filter)
  end

  def max(
    expr : Focus::Expression,
    distinct : Bool = false,
    filter : Focus::BoolExpression? = nil,
  ) : AggregateExpression
    AggregateExpression.new("MAX", expr, distinct, filter)
  end
end
