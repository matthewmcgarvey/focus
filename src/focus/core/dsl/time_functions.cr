# SQL functions for the current date and time.
module Focus::Dsl::TimeFunctions
  # Returns the current date.
  def current_date : Focus::DateExpression
    func = Focus::FunctionExpression.new("CURRENT_DATE", no_brackets: true)
    Focus::DateExpression.new(func)
  end

  # Returns the current time.
  def current_time : Focus::TimeExpression
    func = Focus::FunctionExpression.new("CURRENT_TIME", no_brackets: true)
    Focus::TimeExpression.new(func)
  end
end
