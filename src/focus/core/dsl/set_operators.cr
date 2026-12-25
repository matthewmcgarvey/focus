# Set operators for combining SELECT statements.
module Focus::Dsl::SetOperators
  # Combines two queries and removes duplicate rows.
  def union(rhs : Focus::SelectStatement) : Focus::SetStatement
    build_set_statement(:union, rhs)
  end

  # Combines two queries and retains duplicate rows.
  def union_all(rhs : Focus::SelectStatement) : Focus::SetStatement
    build_set_statement(:union_all, rhs)
  end

  # Returns rows present in both queries.
  def intersect(rhs : Focus::SelectStatement) : Focus::SetStatement
    build_set_statement(:intersect, rhs)
  end

  # Returns rows from the left query that are absent from the right query.
  def except(rhs : Focus::SelectStatement) : Focus::SetStatement
    build_set_statement(:except, rhs)
  end
end
