class Focus::BoolLiteral < Focus::BoolExpression
  include Focus::Parameter

  # ameba:disable Naming/QueryBoolMethods
  getter value : Bool

  def initialize(@value : Bool)
  end
end
