module Focus::PG::Statements::Dsl::SetOperators
  def intersect_all(rhs : Focus::SelectStatement) : Focus::SetStatement
    Focus::PG::SetStatement.new(:intersect_all, self, rhs)
  end

  def except_all(rhs : Focus::SelectStatement) : Focus::SetStatement
    Focus::PG::SetStatement.new(:except_all, self, rhs)
  end
end
