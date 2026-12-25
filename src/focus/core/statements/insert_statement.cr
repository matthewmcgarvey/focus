# A composable INSERT statement.
abstract class Focus::InsertStatement < Focus::Statement
  getter insert_clause : Focus::InsertClause
  getter values_clause : Focus::ValuesClause?
  getter query_clause : Focus::QueryClause?
  getter conflict_clause : Focus::OnConflictClause?
  getter set_clause : Focus::SetClause?
  getter returning_clause : Focus::ReturningClause?

  def initialize(@insert_clause : Focus::InsertClause)
  end

  # Adds a VALUES row to the insert.
  def values(*raw_values) : self
    @values_clause ||= Focus::ValuesClause.new
    clause = self.values_clause
    raise "unreachable" if clause.nil?

    row = [] of Focus::Expression
    raw_values.each do |raw|
      row << if raw.is_a?(Focus::Expression)
        raw
      else
        Focus::GenericValueExpression.new(raw)
      end
    end
    clause.add_row(row)
    self
  end

  # Uses the SELECT query as the insert source.
  def query(query : Focus::SelectStatement) : self
    @query_clause = Focus::QueryClause.new(query)
    self
  end

  # Configures conflict handling for the given unique-key columns.
  def on_conflict(*columns : Focus::Column) : self
    column_names = columns.map { |column| Focus::ColumnToken.new(column.as(Focus::Column).column_name) }
    @conflict_clause = Focus::OnConflictClause.new(column_names.to_a)
    self
  end

  # Configures conflict handling without naming a conflict target.
  def on_conflict : self
    column_names = [] of Focus::ColumnToken
    @conflict_clause = Focus::OnConflictClause.new(column_names)
    self
  end

  # Updates the target row when a conflict occurs.
  def do_update : self
    @conflict_clause.try(&.do_update)
    self
  end

  # Ignores the row when a conflict occurs.
  def do_nothing : self
    @conflict_clause.try(&.do_nothing)
    self
  end

  # Sets a target column to an expression or subquery.
  def set(column : Focus::Column, expr : Focus::Expression | Focus::SelectStatement) : self
    @set_clause ||= Focus::SetClause.new
    col_token = Focus::ColumnToken.new(column.column_name)
    @set_clause.try(&.add_column(col_token, expr))
    self
  end

  # Sets a target column to a literal value.
  def set(column : Focus::Column, val : T) : self forall T
    expr = Focus::GenericValueExpression.new(val)
    set(column, expr)
  end

  # Adds a RETURNING projection.
  def returning(*returning_vals : Focus::Expression) : self
    @returning_clause = Focus::ReturningClause.new(returning_vals.select(Focus::Expression))
    self
  end

  def statement_type : Focus::SqlFormatter::StatementType
    Focus::SqlFormatter::StatementType::INSERT_STMT_TYPE
  end

  def ordered_clauses : Array(Focus::Clause)
    [
      insert_clause,
      values_clause,
      query_clause,
      conflict_clause,
      set_clause,
      returning_clause,
    ].compact
  end
end
