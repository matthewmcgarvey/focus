# SQLite-specific date and time functions.
module Focus::SQLite::Dsl::TimeFunctions
  def current_timestamp : Focus::TimestampExpression
    func = Focus::FunctionExpression.new("CURRENT_TIMESTAMP", no_brackets: true)
    Focus::TimestampExpression.new(func)
  end
end
