class Focus::CaseExpression < Focus::Expression
  getter branches : Array(Tuple(Focus::BoolExpression, Focus::Expression))
  getter else_expression : Focus::Expression?

  def initialize(@branches : Array(Tuple(Focus::BoolExpression, Focus::Expression)), @else_expression : Focus::Expression? = nil)
    raise ArgumentError.new("CASE requires at least one WHEN branch") if branches.empty?
  end
end

class Focus::CaseBuilder
  getter branches : Array(Tuple(Focus::BoolExpression, Focus::Expression))

  def initialize(condition : Focus::BoolExpression, result : Focus::Expression)
    @branches = [{condition, result}] of Tuple(Focus::BoolExpression, Focus::Expression)
  end

  def when(condition : Focus::BoolExpression, result : Focus::Expression) : self
    branches << {condition, result}
    self
  end

  def else(result : Focus::Expression) : Focus::CaseExpression
    Focus::CaseExpression.new(branches, result)
  end

  # Finish a CASE without an ELSE branch; SQL evaluates it to NULL when no WHEN matches.
  def finish : Focus::CaseExpression
    Focus::CaseExpression.new(branches)
  end
end
