class Focus::IntWindowExpression(INT_TYPE) < Focus::IntExpression(INT_TYPE)
  def initialize(@inner : Focus::Expression)
  end

  def over : Focus::IntExpression(INT_TYPE)
    window_expr = Focus::WindowExpression.new(self, [] of Focus::Window)
    Focus::IntExpression(INT_TYPE).new(window_expr)
  end

  def over(*windows : Focus::Window) : Focus::IntExpression(INT_TYPE)
    window_expr = Focus::WindowExpression.new(self, windows.to_a(&.as(Focus::Window)))
    Focus::IntExpression(INT_TYPE).new(window_expr)
  end
end
