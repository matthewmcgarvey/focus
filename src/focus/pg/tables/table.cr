# A PostgreSQL table that builds PostgreSQL-dialect statements.
class Focus::PG::Table < Focus::Table
  getter dialect : Focus::Dialect = Focus::PG::Dialect.new

  def select(*fields : Focus::Expression | Array(Focus::Expression)) : Focus::PG::SelectStatement
    Focus::PG.select(*fields).from(self)
  end

  def select : Focus::PG::SelectStatement
    Focus::PG.select.from(self)
  end

  def lock : Focus::PG::LockStatement
    Focus::PG::LockStatement.new(self)
  end

  def xmin : Focus::PG::XidColumn
    Focus::PG::XidColumn.new("xmin", system_column_table_name)
  end

  def xmax : Focus::PG::XidColumn
    Focus::PG::XidColumn.new("xmax", system_column_table_name)
  end

  def cmin : Focus::PG::CidColumn
    Focus::PG::CidColumn.new("cmin", system_column_table_name)
  end

  def cmax : Focus::PG::CidColumn
    Focus::PG::CidColumn.new("cmax", system_column_table_name)
  end

  def ctid : Focus::PG::TidColumn
    Focus::PG::TidColumn.new("ctid", system_column_table_name)
  end

  def tableoid : Focus::PG::OidColumn
    Focus::PG::OidColumn.new("tableoid", system_column_table_name)
  end

  def insert(*columns : Focus::Column) : Focus::PG::InsertStatement
    column_names = columns.map { |column| Focus::ColumnToken.new(column.as(Focus::Column).column_name) }
    expr = Focus::InsertClause.new(self, column_names.to_a)
    Focus::PG::InsertStatement.new(expr)
  end

  def update : Focus::PG::UpdateStatement
    update_clause = Focus::UpdateClause.new(self)
    Focus::PG::UpdateStatement.new(update_clause)
  end

  def delete : Focus::PG::DeleteStatement
    delete_clause = Focus::DeleteClause.new(self)
    Focus::PG::DeleteStatement.new(delete_clause)
  end

  private def system_column_table_name : String
    table_alias || table_name
  end
end
