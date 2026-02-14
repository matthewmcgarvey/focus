class Focus::FloatWindowExpression(FLOAT_TYPE) < Focus::FloatExpression(FLOAT_TYPE)
  def initialize(@inner : Focus::Expression)
  end

  def over : Focus::FloatExpression(FLOAT_TYPE)
    window_expr = Focus::WindowExpression.new(self, [] of Focus::Window)
    Focus::FloatExpression(FLOAT_TYPE).new(window_expr)
  end

  def over(*windows : Focus::Window) : Focus::FloatExpression(FLOAT_TYPE)
    window_expr = Focus::WindowExpression.new(self, windows.to_a(&.as(Focus::Window)))
    Focus::FloatExpression(FLOAT_TYPE).new(window_expr)
  end
end
