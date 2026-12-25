# Helpers for combining boolean predicates.
module Focus::Dsl::WhereHelpers
  # Combines predicates with SQL AND.
  def and(*expressions : Focus::BoolExpression) : BoolExpression
    expressions.reduce { |acc, expr| acc.and(expr) }
  end

  # Combines predicates with SQL OR.
  def or(*conditions : Focus::BoolExpression) : BoolExpression
    expressions.reduce { |acc, expr| acc.or(expr) }
  end
end
