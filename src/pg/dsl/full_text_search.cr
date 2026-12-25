module Focus::PG::Dsl::FullTextSearch
  def to_tsvector(document : Focus::StringExpression) : Focus::PG::TsvectorExpression
    expression = Focus::FunctionExpression.new("to_tsvector", [document] of Focus::Expression)
    Focus::PG::TsvectorExpression.new(expression)
  end

  def plainto_tsquery(query : Focus::StringExpression) : Focus::PG::TsqueryExpression
    expression = Focus::FunctionExpression.new("plainto_tsquery", [query] of Focus::Expression)
    Focus::PG::TsqueryExpression.new(expression)
  end
end
