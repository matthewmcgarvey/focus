# A SQLite table that builds SQLite-dialect statements.
class Focus::SQLite::Table < Focus::Table
  getter dialect : Focus::Dialect = Focus::SQLite::Dialect.new

  def select(*fields : Focus::Expression | Array(Focus::Expression)) : Focus::SQLite::SelectStatement
    Focus::SQLite.select(*fields).from(self)
  end

  def select : Focus::SQLite::SelectStatement
    Focus::SQLite.select.from(self)
  end

  # Returns SQLite's hidden rowid pseudo-column for a rowid table.
  # It is unavailable on WITHOUT ROWID tables and can be shadowed by a declared column.
  def rowid : Focus::IntColumn(Int64)
    Focus::IntColumn(Int64).new("rowid", table_alias || table_name)
  end

  def insert(*columns : Focus::Column) : Focus::SQLite::InsertStatement
    column_names = columns.map { |column| Focus::ColumnToken.new(column.as(Focus::Column).column_name) }
    expr = Focus::InsertClause.new(self, column_names.to_a)
    Focus::SQLite::InsertStatement.new(expr)
  end

  def update : Focus::SQLite::UpdateStatement
    update_clause = Focus::UpdateClause.new(self)
    Focus::SQLite::UpdateStatement.new(update_clause)
  end

  def delete : Focus::SQLite::DeleteStatement
    delete_clause = Focus::DeleteClause.new(self)
    Focus::SQLite::DeleteStatement.new(delete_clause)
  end
end
