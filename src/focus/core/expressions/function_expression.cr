class Focus::FunctionExpression < Focus::Expression
  getter name : String
  getter! parameters : Array(Focus::Expression)
  getter? no_brackets : Bool

  def initialize(@name : String, @parameters : Array(Focus::Expression)? = nil, @no_brackets : Bool = false)
  end

  def over : Focus::WindowExpression
    Focus::WindowExpression.new(self, [] of Focus::Window)
  end

  def over(*windows : Focus::Window) : Focus::WindowExpression
    Focus::WindowExpression.new(self, windows.to_a(&.as(Focus::Window)))
  end
end
