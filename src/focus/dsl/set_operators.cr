module Focus::Dsl::SetOperators
  def union(rhs : Focus::SelectStatement) : Focus::SetStatement
    build_set_statement(:union, rhs)
  end

  def union_all(rhs : Focus::SelectStatement) : Focus::SetStatement
    build_set_statement(:union_all, rhs)
  end

  def intersect(rhs : Focus::SelectStatement) : Focus::SetStatement
    build_set_statement(:intersect, rhs)
  end

  def intersect_all(rhs : Focus::SelectStatement) : Focus::SetStatement
    build_set_statement(:intersect_all, rhs)
  end

  def except(rhs : Focus::SelectStatement) : Focus::SetStatement
    build_set_statement(:except, rhs)
  end

  def except_all(rhs : Focus::SelectStatement) : Focus::SetStatement
    build_set_statement(:except_all, rhs)
  end
end
