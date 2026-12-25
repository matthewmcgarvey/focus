module Focus::Dsl::TableFunctions
  def table_function(name : String, dialect : Focus::Dialect, *arguments : Focus::Expression) : Focus::TableFunction
    Focus::TableFunction.new(name, arguments.to_a.select(Focus::Expression), dialect)
  end
end
