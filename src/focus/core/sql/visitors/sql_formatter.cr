# Renders a statement tree as SQL and collects bound parameters.
class Focus::SqlFormatter < Focus::SqlVisitor
  WHITESPACE_BYTE = 32_u8

  enum StatementType
    SELECT_STMT_TYPE
    INSERT_STMT_TYPE
    UPDATE_STMT_TYPE
    DELETE_STMT_TYPE
    SET_STMT_TYPE
    LOCK_STMT_TYPE
    UNLOCK_STMT_TYPE
    WITH_STMT_TYPE
    EXPLAIN_STMT_TYPE
  end

  private property statement_type : StatementType?
  private getter sql_string_builder = String::Builder.new
  getter parameters = [] of DB::Any

  def visit_statement(statement : Focus::WithStatement) : Nil
    self.statement_type = statement.statement_type
    write statement.recursive? ? "WITH RECURSIVE " : "WITH "
    visit_list statement.ctes
    statement.primary_statement.try(&.accept(self))
  end

  def visit_statement(statement : Focus::ExplainStatement) : Nil
    self.statement_type = statement.statement_type
    write "#{statement.explain_prefix} "
    statement.statement.accept(self)
  end

  def visit_statement(statement : Focus::SetStatement) : Nil
    self.statement_type = statement.statement_type
    statement.lhs.accept(self)
    write "#{statement.operator.to_s.sub('_', ' ')} "
    statement.rhs.accept(self)
    statement.order_by_clauses.try(&.accept(self))
    statement.limit_clause.try(&.accept(self))
    statement.offset_clause.try(&.accept(self))
  end

  def visit_statement(statement : Focus::Statement) : Nil
    self.statement_type = statement.statement_type
    statement.ordered_clauses.each(&.accept(self))
  end

  def visit_clause(clause : Focus::SelectClause) : Nil
    write "SELECT "
    if clause.distinct?
      write "DISTINCT "
      distinct_on_columns = clause.distinct_on_columns
      if distinct_on_columns && !distinct_on_columns.empty?
        write "ON "
        wrap_in_parens { visit_list distinct_on_columns }
      end
    end
    visit_list(clause.projections)
  end

  def visit_clause(clause : Focus::UsingClause) : Nil
    write "USING "
    clause.table.accept(self)
  end

  def visit_clause(clause : Focus::FromClause) : Nil
    write "FROM "
    clause.table.accept(self)
  end

  def visit_clause(clause : Focus::WhereClause) : Nil
    write "WHERE "
    render_unwrapped(clause.expression)
  end

  def visit_clause(clause : Focus::OrderByListClause) : Nil
    write "ORDER BY "
    visit_list clause.order_bys
  end

  def visit_clause(clause : Focus::OrderByClause) : Nil
    clause.expression.accept(self)
    case clause.order_type
    when Focus::OrderByClause::OrderType::ASCENDING
      write "ASC "
    when Focus::OrderByClause::OrderType::DESCENDING
      write "DESC "
    end
    clause.is_nulls_first.try do |nulls_first|
      write "NULLS #{nulls_first ? "FIRST" : "LAST"} "
    end
  end

  def visit_clause(clause : Focus::LimitClause) : Nil
    write "LIMIT "
    write_placeholder
    parameters << clause.limit
  end

  def visit_clause(clause : Focus::OffsetClause) : Nil
    write "OFFSET "
    write_placeholder
    parameters << clause.offset
  end

  def visit_clause(clause : Focus::GroupByClause) : Nil
    write "GROUP BY "
    visit_list clause.group_bys
  end

  def visit_clause(clause : Focus::HavingClause) : Nil
    write "HAVING "
    render_unwrapped(clause.expression)
  end

  def visit_clause(clause : Focus::InsertClause) : Nil
    write "INSERT INTO "
    clause.table.accept(self)
    wrap_in_parens { visit_list(clause.columns) }
  end

  def visit_clause(clause : Focus::ValuesClause) : Nil
    write "VALUES "
    visit_list clause.rows
  end

  def visit_clause(clause : Focus::ValuesClause::Row) : Nil
    wrap_in_parens { visit_list(clause.values) }
  end

  def visit_clause(clause : Focus::OnConflictClause) : Nil
    write "ON CONFLICT "
    if !clause.columns.empty?
      wrap_in_parens { visit_list(clause.columns) }
    end
    write "#{clause.action} "
  end

  def visit_clause(clause : Focus::QueryClause) : Nil
    clause.query.accept(self)
  end

  def visit_clause(clause : Focus::ReturningClause) : Nil
    write "RETURNING "
    visit_list clause.columns
  end

  def visit_clause(clause : Focus::UpdateClause) : Nil
    write "UPDATE "
    clause.table.accept(self)
  end

  def visit_clause(clause : Focus::SetClause) : Nil
    write "SET "
    visit_list clause.set_columns
  end

  def visit_clause(clause : Focus::SetClause::Column) : Nil
    clause.column.accept(self)
    write "= "
    if clause.value.is_a?(Focus::SelectStatement)
      wrap_in_parens { clause.value.accept(self) }
    else
      clause.value.accept(self)
    end
  end

  def visit_clause(clause : Focus::DeleteClause) : Nil
    write "DELETE FROM "
    clause.table.accept(self)
  end

  def visit_clause(clause : Focus::ForClause) : Nil
    write "FOR "
    case clause.strength
    when .update?        then write "UPDATE "
    when .no_key_update? then write "NO KEY UPDATE "
    when .share?         then write "SHARE "
    when .key_share?     then write "KEY SHARE "
    end

    tables = clause.tables
    if tables && !tables.empty?
      remove_last_blank
      write " OF "
      visit_list tables
    end

    case clause.wait_policy
    when .nil?
      # do nothing
    when .nowait?
      write "NOWAIT "
    when .skip_locked?
      write "SKIP LOCKED "
    end
  end

  def visit_clause(clause : Focus::Clause) : Nil
    raise "shouldn't get here. implement #{clause.class} handling"
  end

  def visit_expression(expression : Focus::AliasedExpression) : Nil
    expression.inner.accept(self)
    write "AS "
    write_identifier(expression.alias)
    write " "
  end

  def visit_expression(expression : Focus::BetweenOperatorExpression) : Nil
    expression.expression.accept(self)
    write "NOT " if expression.negated?
    write "BETWEEN "
    expression.min.accept(self)
    write "AND "
    expression.max.accept(self)
  end

  def visit_expression(expression : Focus::CaseExpression) : Nil
    write "CASE "
    expression.branches.each do |condition, result|
      write "WHEN "
      condition.accept(self)
      write "THEN "
      result.accept(self)
    end
    if else_expression = expression.else_expression
      write "ELSE "
      else_expression.accept(self)
    end
    write "END "
  end

  def visit_expression(expression : Focus::ComplexExpression) : Nil
    write "("
    expression.inner.accept(self)
    remove_last_blank
    write ") "
  end

  # Renders a BoolExpression without outer parentheses (for top-level contexts)
  private def render_unwrapped(expression : Focus::BoolExpression) : Nil
    if inner = expression.inner
      if inner.is_a?(Focus::ComplexExpression)
        # Skip the ComplexExpression's parentheses, render its inner directly
        inner.inner.accept(self)
      else
        inner.accept(self)
      end
    else
      # No inner expression (e.g., BoolColumn), render normally
      expression.accept(self)
    end
  end

  def visit_expression(expression : Focus::WindowExpression) : Nil
    expression.inner.accept(self)
    write "OVER "
    wrap_in_parens { expression.windows.each(&.accept(self)) }
  end

  def visit_expression(expression : Focus::BoolExpression) : Nil
    expression.inner.try(&.accept(self))
  end

  def visit_expression(expression : Focus::BinaryExpression) : Nil
    expression.left.accept(self)
    write "#{expression.operator} "
    expression.right.accept(self)
  end

  def visit_expression(expression : Focus::IntExpression(T)) : Nil forall T
    expression.inner.try(&.accept(self))
  end

  def visit_expression(expression : Focus::FloatExpression(T)) : Nil forall T
    expression.inner.try(&.accept(self))
  end

  def visit_expression(expression : Focus::StringExpression) : Nil
    expression.inner.try(&.accept(self))
  end

  def visit_expression(expression : Focus::DateExpression) : Nil
    expression.inner.try(&.accept(self))
  end

  def visit_expression(expression : Focus::TimestampExpression) : Nil
    expression.inner.try(&.accept(self))
  end

  def visit_expression(expression : Focus::TimestampTzExpression) : Nil
    expression.inner.try(&.accept(self))
  end

  def visit_expression(expression : Focus::TimeExpression) : Nil
    expression.inner.try(&.accept(self))
  end

  def visit_expression(expression : Focus::IntervalExpression) : Nil
    expression.inner.try(&.accept(self))
  end

  def visit_expression(expression : Focus::JsonbExpression) : Nil
    expression.inner.try(&.accept(self))
  end

  def visit_expression(expression : Focus::WildcardExpression) : Nil
    if table_name = expression.table_name
      write_identifier(table_name)
      write "."
    end
    write "* "
  end

  def visit_expression(expression : Focus::AggregateExpression) : Nil
    write expression.type.to_s
    wrap_in_parens do
      write "DISTINCT " if expression.distinct?
      expression.argument.accept(self)
    end
    if filter = expression.filter
      write "FILTER "
      wrap_in_parens do
        write "WHERE "
        render_unwrapped(filter)
      end
    end
  end

  def visit_expression(expression : Focus::FunctionExpression) : Nil
    name = expression.name.presence
    write name if name

    if !expression.no_brackets?
      wrap_in_parens { visit_list(expression.parameters) }
    end
  end

  def visit_expression(expression : Focus::StatementExpression) : Nil
    wrap_in_parens { expression.statement.accept(self) }
  end

  def visit_expression(expression : Focus::CastExpression) : Nil
    write "CAST("
    expression.expression.accept(self)
    write "AS "
    write expression.cast_type
    write ") "
  end

  def visit_expression(expression : Focus::ValueExpression) : Nil
    write_placeholder
    parameters << expression.value
  end

  def visit_expression(expression : Focus::PostfixOperatorExpression)
    expression.expression.accept(self)
    write "#{expression.operator} "
  end

  def visit_expression(expression : Focus::PrefixOperatorExpression)
    write "#{expression.operator} "
    expression.expression.accept(self)
  end

  def visit_expression(expression : Focus::NullLiteral)
    write "NULL "
  end

  def visit_expression(expression : Focus::ColumnReferenceExpression)
    if table_name = expression.table_name
      write_identifier table_name
      write "."
    end
    write_identifier(expression.column_name)
    write " "
  end

  def visit_expression(expression : Focus::Expression) : Nil
    raise "shouldn't get here. implement visit_expression for #{expression.class}"
  end

  def visit_literal(literal : Focus::JsonbLiteral) : Nil
    write_placeholder
    parameters << literal.value.to_json
  end

  def visit_literal(literal : Focus::Parameter) : Nil
    if !literal.is_a?(Focus::ArrayLiteral)
      write_placeholder
      parameters << literal.value
    end
  end

  def visit_column(column : Focus::Column) : Nil
    if subquery = column.subquery
      write_identifier(subquery.alias)
      write "."
    elsif table_name = column.table_name
      write_identifier(table_name)
      write "."
    end
    write_identifier(column.column_name)
    write " "
  end

  def visit_table(table : Focus::CommonTableExpression) : Nil
    if statement_type == StatementType::WITH_STMT_TYPE
      write_identifier table.alias
      write " AS "
      wrap_in_parens { table.statement.accept(self) }
    else
      write_identifier table.alias
      write " "
    end
  end

  def visit_table(table : Focus::SelectTable) : Nil
    wrap_in_parens { table.statement.accept(self) }
    write_identifier table.alias
    write " "
  end

  def visit_table(table : Focus::LateralTable) : Nil
    write "LATERAL "
    wrap_in_parens { table.statement.accept(self) }
    write_identifier table.alias
    write " "
  end

  def visit_table(table : Focus::TableFunction) : Nil
    table.name.split('.').each_with_index do |identifier, index|
      write "." if index > 0
      write_identifier(identifier)
    end
    write "("
    visit_list(table.arguments)
    remove_last_blank unless table.arguments.empty?
    write ") "
    if table_alias = table.table_alias
      write "AS "
      write_identifier(table_alias)
      write " "
    end
  end

  def visit_table(table : Focus::JoinTable) : Nil
    table.lhs.accept(self)

    case table.join_type
    when Focus::JoinTable::JoinType::INNER
      write "INNER JOIN "
    when Focus::JoinTable::JoinType::LEFT
      write "LEFT JOIN "
    when Focus::JoinTable::JoinType::RIGHT
      write "RIGHT JOIN "
    when Focus::JoinTable::JoinType::FULL
      write "FULL OUTER JOIN "
    when Focus::JoinTable::JoinType::CROSS
      write "CROSS JOIN "
    end

    table.rhs.accept(self)
    if using_columns = table.using_columns
      write "USING "
      wrap_in_parens { visit_list(using_columns) }
    elsif condition = table.condition
      write "ON "
      render_unwrapped(condition)
    end
  end

  def visit_table(table : Focus::Table) : Nil
    if schema_name = table.schema_name
      write_identifier(schema_name)
      write "."
    end
    write_identifier(table.table_name)
    write " "
    if table_alias = table.table_alias
      write_identifier(table_alias)
      write " "
    end
  end

  def visit_table(table : Focus::SerializableTable) : Nil
    raise "shouldn't get here. implement #{table.class} handling"
  end

  def visit_window(window : Focus::Window) : Nil
    if partition_by = window.partition_by
      write "PARTITION BY "
      visit_list(partition_by)
    end
    window.order_by.try(&.accept(self))
    if frame = window.frame
      write "#{frame.mode} BETWEEN #{frame.start_bound.to_sql} AND #{frame.end_bound.to_sql} "
    end
  end

  def visit_token(token : Focus::ColumnToken) : Nil
    write_identifier(token.column)
    write " "
  end

  def visit_token(token : Focus::Token) : Nil
    raise "should get here. implement #{token.class} handling"
  end

  # Returns the rendered SQL string.
  def to_sql : String
    sql_string_builder.to_s.strip
  end

  protected def visit_list(expressions : Array)
    expressions.each_with_index do |expression, idx|
      if idx > 0
        remove_last_blank
        write ", "
      end

      if expression.is_a?(Focus::BoolExpression)
        render_unwrapped(expression)
      else
        expression.accept(self)
      end
    end
  end

  protected def remove_last_blank
    sql_string_builder.chomp!(WHITESPACE_BYTE)
  end

  protected def write_placeholder
    write "? "
  end

  protected def write_identifier(name : String)
    if should_quote?(name)
      write quoted(name)
    else
      write name
    end
  end

  protected def write(str : String)
    sql_string_builder << str
  end

  protected def should_quote?(str : String)
    str.each_char_with_index do |char, idx|
      next if (char.number? && idx > 0) || char == '_'
      return true if !char.letter? || char.uppercase?
    end
    false
  end

  protected def quoted(str : String)
    %["#{str}"]
  end

  protected def wrap_in_parens(&)
    write "("
    yield
    remove_last_blank
    write ") "
  end
end
