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

  def unbounded_preceding : Focus::WindowFrameBound
    Focus::WindowFrameBound.unbounded_preceding
  end

  def preceding(offset : Int32) : Focus::WindowFrameBound
    Focus::WindowFrameBound.preceding(offset)
  end

  def current_row : Focus::WindowFrameBound
    Focus::WindowFrameBound.current_row
  end

  def following(offset : Int32) : Focus::WindowFrameBound
    Focus::WindowFrameBound.following(offset)
  end

  def unbounded_following : Focus::WindowFrameBound
    Focus::WindowFrameBound.unbounded_following
  end

  def rows_between(start_bound : Focus::WindowFrameBound, end_bound : Focus::WindowFrameBound) : Focus::Window
    window_frame(Focus::WindowFrame::Mode::ROWS, start_bound, end_bound)
  end

  def range_between(start_bound : Focus::WindowFrameBound, end_bound : Focus::WindowFrameBound) : Focus::Window
    window_frame(Focus::WindowFrame::Mode::RANGE, start_bound, end_bound)
  end

  def groups_between(start_bound : Focus::WindowFrameBound, end_bound : Focus::WindowFrameBound) : Focus::Window
    window_frame(Focus::WindowFrame::Mode::GROUPS, start_bound, end_bound)
  end

  private def int_window_function(name : String) : Focus::IntWindowExpression(Int64)
    func = Focus::FunctionExpression.new(name, [] of Focus::Expression)
    Focus::IntWindowExpression(Int64).new(func)
  end

  private def float_window_function(name : String) : Focus::FloatWindowExpression(Float64)
    func = Focus::FunctionExpression.new(name, [] of Focus::Expression)
    Focus::FloatWindowExpression(Float64).new(func)
  end

  private def window_frame(
    mode : Focus::WindowFrame::Mode,
    start_bound : Focus::WindowFrameBound,
    end_bound : Focus::WindowFrameBound,
  ) : Focus::Window
    frame = Focus::WindowFrame.new(mode, start_bound, end_bound)
    Focus::Window.new(frame: frame)
  end
end
