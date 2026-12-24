module Focus::Dsl::WindowFunctions
  def row_number : Focus::IntWindowExpression(Int64)
    int_window_function("ROW_NUMBER")
  end

  def rank : Focus::IntWindowExpression(Int64)
    int_window_function("RANK")
  end

  def dense_rank : Focus::IntWindowExpression(Int64)
    int_window_function("DENSE_RANK")
  end

  def percent_rank : Focus::FloatWindowExpression(Float64)
    float_window_function("PERCENT_RANK")
  end

  def cume_dist : Focus::FloatWindowExpression(Float64)
    float_window_function("CUME_DIST")
  end

  def ntile(buckets : Focus::IntExpression(T)) : Focus::IntWindowExpression(Int64) forall T
    Focus::IntWindowExpression(Int64).new(
      Focus::FunctionExpression.new("NTILE", [buckets] of Focus::Expression)
    )
  end

  def lag(value : Focus::Expression) : Focus::FunctionExpression
    Focus::FunctionExpression.new("LAG", [value] of Focus::Expression)
  end

  def lag(value : Focus::Expression, offset : Focus::IntExpression(T)) : Focus::FunctionExpression forall T
    Focus::FunctionExpression.new("LAG", [value, offset] of Focus::Expression)
  end

  def lag(value : Focus::Expression, offset : Focus::IntExpression(T), default : Focus::Expression) : Focus::FunctionExpression forall T
    Focus::FunctionExpression.new("LAG", [value, offset, default] of Focus::Expression)
  end

  def lead(value : Focus::Expression) : Focus::FunctionExpression
    Focus::FunctionExpression.new("LEAD", [value] of Focus::Expression)
  end

  def lead(value : Focus::Expression, offset : Focus::IntExpression(T)) : Focus::FunctionExpression forall T
    Focus::FunctionExpression.new("LEAD", [value, offset] of Focus::Expression)
  end

  def lead(value : Focus::Expression, offset : Focus::IntExpression(T), default : Focus::Expression) : Focus::FunctionExpression forall T
    Focus::FunctionExpression.new("LEAD", [value, offset, default] of Focus::Expression)
  end

  def first_value(value : Focus::Expression) : Focus::FunctionExpression
    Focus::FunctionExpression.new("FIRST_VALUE", [value] of Focus::Expression)
  end

  def last_value(value : Focus::Expression) : Focus::FunctionExpression
    Focus::FunctionExpression.new("LAST_VALUE", [value] of Focus::Expression)
  end

  def nth_value(value : Focus::Expression, nth : Focus::IntExpression(T)) : Focus::FunctionExpression forall T
    Focus::FunctionExpression.new("NTH_VALUE", [value, nth] of Focus::Expression)
  end

  def partition_by(*exprs : Focus::Expression) : Focus::Window
    Focus::Window.new(partition_by: exprs.to_a(&.as(Focus::Expression)))
  end

  def order_by(*order_bys : Focus::OrderByClause) : Focus::Window
    order_by_list = Focus::OrderByListClause.new(order_bys.to_a)
    Focus::Window.new(order_by: order_by_list)
  end

  private def int_window_function(name : String) : Focus::IntWindowExpression(Int64)
    func = Focus::FunctionExpression.new(name, [] of Focus::Expression)
    Focus::IntWindowExpression(Int64).new(func)
  end

  private def float_window_function(name : String) : Focus::FloatWindowExpression(Float64)
    func = Focus::FunctionExpression.new(name, [] of Focus::Expression)
    Focus::FloatWindowExpression(Float64).new(func)
  end
end
