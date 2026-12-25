module Focus::SQLite::Statement
  def dialect : Focus::Dialect
    Focus::SQLite::Dialect.new
  end

  def explain : Focus::SQLite::ExplainStatement
    Focus::SQLite::ExplainStatement.new(self)
  end

  def explain_query_plan : Focus::SQLite::ExplainStatement
    Focus::SQLite::ExplainStatement.new(self, Focus::SQLite::ExplainStatement::Mode::QUERY_PLAN)
  end
end
