# Query and join operations shared by tables and derived relations.
module Focus::ReadableTable
  abstract def dialect : Focus::Dialect

  # Starts a SELECT from this relation, projecting the given expressions.
  def select(*fields : Focus::Expression | Array(Focus::Expression)) : Focus::SelectStatement
    expressions = fields.to_a.flatten.select(Focus::Expression)
    dialect.select(expressions).from(self)
  end

  # Starts a SELECT from this relation with a wildcard projection.
  def select : Focus::SelectStatement
    dialect.select.from(self)
  end

  # Builds an inner join, optionally constrained by an ON expression.
  def join(right : Focus::ReadableTable, on : Focus::BoolExpression? = nil) : Focus::JoinTable
    inner_join(right, on)
  end

  # Builds an inner join, optionally constrained by an ON expression.
  def inner_join(right : Focus::ReadableTable, on : Focus::BoolExpression? = nil) : Focus::JoinTable
    Focus::JoinTable.new(
      lhs: self,
      rhs: right,
      join_type: Focus::JoinTable::JoinType::INNER,
      condition: on
    )
  end

  # Builds a left outer join.
  def left_join(right : Focus::ReadableTable, on : Focus::BoolExpression? = nil) : Focus::JoinTable
    Focus::JoinTable.new(
      lhs: self,
      rhs: right,
      join_type: Focus::JoinTable::JoinType::LEFT,
      condition: on
    )
  end

  # Builds a right outer join.
  def right_join(right : Focus::ReadableTable, on : Focus::BoolExpression? = nil) : Focus::JoinTable
    build_join(right, Focus::JoinTable::JoinType::RIGHT, on)
  end

  # Builds a full outer join.
  def full_join(right : Focus::ReadableTable, on : Focus::BoolExpression? = nil) : Focus::JoinTable
    build_join(right, Focus::JoinTable::JoinType::FULL, on)
  end

  # Builds an inner join using the given columns.
  def join_using(right : Focus::ReadableTable, *columns : Focus::Column) : Focus::JoinTable
    build_join_using(right, Focus::JoinTable::JoinType::INNER, columns.to_a.select(Focus::Column))
  end

  # Builds a left outer join using the given columns.
  def left_join_using(right : Focus::ReadableTable, *columns : Focus::Column) : Focus::JoinTable
    build_join_using(right, Focus::JoinTable::JoinType::LEFT, columns.to_a.select(Focus::Column))
  end

  # Builds a right outer join using the given columns.
  def right_join_using(right : Focus::ReadableTable, *columns : Focus::Column) : Focus::JoinTable
    build_join_using(right, Focus::JoinTable::JoinType::RIGHT, columns.to_a.select(Focus::Column))
  end

  # Builds a full outer join using the given columns.
  def full_join_using(right : Focus::ReadableTable, *columns : Focus::Column) : Focus::JoinTable
    build_join_using(right, Focus::JoinTable::JoinType::FULL, columns.to_a.select(Focus::Column))
  end

  # Builds a cross join.
  def cross_join(right : Focus::ReadableTable) : Focus::JoinTable
    Focus::JoinTable.new(
      lhs: self,
      rhs: right,
      join_type: Focus::JoinTable::JoinType::CROSS,
      condition: nil
    )
  end

  private def build_join(
    right : Focus::ReadableTable,
    join_type : Focus::JoinTable::JoinType,
    condition : Focus::BoolExpression?,
  ) : Focus::JoinTable
    Focus::JoinTable.new(
      lhs: self,
      rhs: right,
      join_type: join_type,
      condition: condition
    )
  end

  private def build_join_using(
    right : Focus::ReadableTable,
    join_type : Focus::JoinTable::JoinType,
    columns : Array(Focus::Column),
  ) : Focus::JoinTable
    using_columns = columns.map { |column| Focus::ColumnToken.new(column.column_name) }
    Focus::JoinTable.new(
      lhs: self,
      rhs: right,
      join_type: join_type,
      condition: nil,
      using_columns: using_columns
    )
  end
end
