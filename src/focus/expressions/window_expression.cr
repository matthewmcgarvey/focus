class Focus::WindowExpression < Focus::Expression
  getter inner : Focus::Expression
  getter windows : Array(Focus::Window)

  def initialize(@inner : Focus::Expression, @windows : Array(Focus::Window))
  end
end
