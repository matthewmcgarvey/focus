class Focus::SQLite::SelectStatement < Focus::SelectStatement
  include Focus::SQLite::Statement
  include Focus::Dsl::SetOperators

  private def build_set_statement(operator : Focus::SetStatement::SetOperator, rhs : Focus::SelectStatement) : Focus::SetStatement
    Focus::SQLite::SetStatement.new(operator, self, rhs)
  end
end
