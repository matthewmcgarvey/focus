# SQLite table-valued function constructor.
module Focus::SQLite::Dsl::TableFunctions
  def table_function(name : String, *arguments : Focus::Expression) : Focus::TableFunction
    Focus::TableFunction.new(name, arguments.to_a.select(Focus::Expression), Focus::SQLite::Dialect.new)
  end
end
