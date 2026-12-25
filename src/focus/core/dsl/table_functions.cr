# Constructs table-valued SQL functions for a specified dialect.
module Focus::Dsl::TableFunctions
  # Creates a table-valued function relation.
  def table_function(name : String, dialect : Focus::Dialect, *arguments : Focus::Expression) : Focus::TableFunction
    Focus::TableFunction.new(name, arguments.to_a.select(Focus::Expression), dialect)
  end
end
