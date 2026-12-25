# Base type for SQL statements.
abstract class Focus::Statement
  include Focus::Queryable

  abstract def ordered_clauses : Array(Focus::Clause)
  abstract def statement_type : Focus::SqlFormatter::StatementType
  abstract def dialect : Focus::Dialect

  def accept(visitor : Focus::SqlVisitor) : Nil
    visitor.visit_statement(self)
  end

  # Renders this statement as SQL with literal values inlined.
  def to_sql
    visitor = dialect.formatter
    accept(visitor)
    visitor.to_sql
  end

  # Renders SQL and returns bound values separately.
  def to_sql_with_args : Tuple(String, Array(DB::Any))
    visitor = dialect.formatter
    accept(visitor)
    {visitor.to_sql, visitor.parameters}
  end
end
