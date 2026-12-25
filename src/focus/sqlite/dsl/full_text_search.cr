# These helpers target SQLite's optional FTS5 extension.
# SQLite FTS5 helper expressions.
module Focus::SQLite::Dsl::FullTextSearch
  # FTS5 table-wide MATCH must use the virtual table's name, not its alias.
  def match(table : Focus::SQLite::Table, query : Focus::StringExpression) : Focus::BoolExpression
    table_reference = Focus::ColumnReferenceExpression.new(table.table_name)
    build_match(table_reference, query)
  end

  # FTS5 also supports matching a specific indexed column.
  def match(column : Focus::Column, query : Focus::StringExpression) : Focus::BoolExpression
    build_match(column, query)
  end

  private def build_match(left : Focus::Expression, query : Focus::StringExpression) : Focus::BoolExpression
    expression = Focus::BinaryExpression.new(left: left, right: query, operator: "MATCH")
    Focus::BoolExpression.new(Focus::ComplexExpression.new(expression))
  end

  def bm25(table : Focus::SQLite::Table, *weights : Focus::NumericExpression) : Focus::FloatExpression(Float64)
    arguments = [table_reference(table)] of Focus::Expression
    arguments.concat(weights.map(&.as(Focus::Expression)))
    Focus::FloatExpression(Float64).new(Focus::FunctionExpression.new("bm25", arguments))
  end

  def highlight(
    table : Focus::SQLite::Table,
    column : Focus::IntExpression(Int32),
    start_marker : Focus::StringExpression,
    end_marker : Focus::StringExpression,
  ) : Focus::StringExpression
    expression = Focus::FunctionExpression.new(
      "highlight",
      [table_reference(table), column, start_marker, end_marker].select(Focus::Expression)
    )
    Focus::StringExpression.new(expression)
  end

  def snippet(
    table : Focus::SQLite::Table,
    column : Focus::IntExpression(Int32),
    start_marker : Focus::StringExpression,
    end_marker : Focus::StringExpression,
    ellipsis : Focus::StringExpression,
    token_count : Focus::IntExpression(Int32),
  ) : Focus::StringExpression
    expression = Focus::FunctionExpression.new(
      "snippet",
      [table_reference(table), column, start_marker, end_marker, ellipsis, token_count].select(Focus::Expression)
    )
    Focus::StringExpression.new(expression)
  end

  private def table_reference(table : Focus::SQLite::Table) : Focus::Expression
    Focus::ColumnReferenceExpression.new(table.table_name)
  end
end
