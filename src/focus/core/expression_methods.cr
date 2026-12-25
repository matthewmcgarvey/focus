# Equality predicates available on typed expressions.
module Focus::ExpressionEquality(T)
  def eq(rhs : T) : Focus::BoolExpression
    _eq(rhs)
  end

  def not_eq(rhs : T) : Focus::BoolExpression
    _not_eq(rhs)
  end

  # ameba:disable Naming/PredicateName
  def is_distinct_from(rhs : T) : Focus::BoolExpression
    _is_distinct_from(rhs)
  end

  # ameba:disable Naming/PredicateName
  def is_not_distinct_from(rhs : T) : Focus::BoolExpression
    _is_not_distinct_from(rhs)
  end
end

# Comparison predicates available on typed expressions.
module Focus::ExpressionComparisons(T)
  include Focus::ExpressionEquality(T)

  def greater_than(rhs : T) : Focus::BoolExpression
    _greater_than(rhs)
  end

  def greater_than_eq(rhs : T) : Focus::BoolExpression
    _greater_than_eq(rhs)
  end

  def less_than(rhs : T) : Focus::BoolExpression
    _less_than(rhs)
  end

  def less_than_eq(rhs : T) : Focus::BoolExpression
    _less_than_eq(rhs)
  end

  def between(min : T, max : T) : Focus::BoolExpression
    _between(min, max, negated: false)
  end

  def not_between(min : T, max : T) : Focus::BoolExpression
    _between(min, max, negated: true)
  end
end

# Arithmetic operations for numeric expressions.
module Focus::NumericOperations(RESULT, RHS)
  def add(rhs : RHS) : RESULT
    RESULT.new(_add(rhs))
  end

  def sub(rhs : RHS) : RESULT
    RESULT.new(_sub(rhs))
  end

  def mul(rhs : RHS) : RESULT
    RESULT.new(_mul(rhs))
  end

  def div(rhs : RHS) : RESULT
    RESULT.new(_div(rhs))
  end

  def mod(rhs : RHS) : RESULT
    RESULT.new(_mod(rhs))
  end
end
