# PostgreSQL array operators and functions.
module Focus::PG::Dsl::ArrayFunctions
  def array_remove(array : Focus::ArrayExpression(T), value : T) : Focus::ArrayExpression(T) forall T
    expression = Focus::FunctionExpression.new("ARRAY_REMOVE", [array, value] of Focus::Expression)
    Focus::ArrayExpression(T).new(expression)
  end

  def any(array : Focus::ArrayExpression(T)) : T forall T
    expression = Focus::FunctionExpression.new("ANY", [array] of Focus::Expression)
    T.new(expression)
  end

  def cardinality(array : Focus::ArrayExpression) : Focus::IntExpression(Int32)
    expression = Focus::FunctionExpression.new("CARDINALITY", [array] of Focus::Expression)
    Focus::IntExpression(Int32).new(expression)
  end

  def array_position(array : Focus::ArrayExpression(T), value : T) : Focus::IntExpression(Int32) forall T
    expression = Focus::FunctionExpression.new("ARRAY_POSITION", [array, value] of Focus::Expression)
    Focus::IntExpression(Int32).new(expression)
  end

  # For UNNEST in a SELECT expression. Use table_function for FROM clauses.
  def unnest(array : Focus::ArrayExpression(T)) : T forall T
    expression = Focus::FunctionExpression.new("UNNEST", [array] of Focus::Expression)
    T.new(expression)
  end
end
