# PostgreSQL table-valued function constructor.
module Focus::PG::Dsl::TableFunctions
  def table_function(name : String, *arguments : Focus::Expression) : Focus::TableFunction
    Focus::TableFunction.new(name, arguments.to_a.select(Focus::Expression), Focus::PG::Dialect.new)
  end
end
