require "../focus"
require "sqlite3"

# SQLite dialect primitives, statements, and DSL helpers.
require "./sqlite/sql/dialect"
require "./sqlite/sql/formatter"
require "./sqlite/statements/statement"
require "./sqlite/tables/table"
require "./sqlite/expressions/jsonb_expression"
require "./sqlite/expressions/json_value_expression"
require "./sqlite/statements/delete_statement"
require "./sqlite/statements/explain_statement"
require "./sqlite/statements/insert_statement"
require "./sqlite/statements/select_statement"
require "./sqlite/statements/set_statement"
require "./sqlite/statements/update_statement"
require "./sqlite/statements/with_statement"
require "./sqlite/dsl/full_text_search"
require "./sqlite/dsl/json_functions"
require "./sqlite/dsl/table_functions"
require "./sqlite/dsl/time_functions"
require "./sqlite/dsl/types"

# SQLite dialect API.
#
# Requiring `focus/sqlite` adds SQLite tables, statements, formatters, and DSL
# helpers to Focus.
module Focus::SQLite
  extend Focus::Dsl::Aggregation
  extend Focus::Dsl::Columns
  extend Focus::Dsl::Types
  extend Focus::Dsl::MathFunctions
  extend Focus::Dsl::StringFunctions
  extend Focus::Dsl::ConditionalFunctions
  extend Focus::Dsl::WhereHelpers
  extend Focus::Dsl::WindowFunctions
  extend Focus::Dsl::TimeFunctions
  extend Focus::SQLite::Dsl::TableFunctions
  extend Focus::SQLite::Dsl::Types
  extend Focus::SQLite::Dsl::TimeFunctions
  extend Focus::SQLite::Dsl::FullTextSearch
  extend Focus::SQLite::Dsl::JsonFunctions

  # Builds a SQLite SELECT projecting the given expressions.
  def self.select(expressions : Array(Focus::Expression)) : Focus::SQLite::SelectStatement
    select_clause = Focus::SelectClause.new(expressions.select(Focus::Expression))
    Focus::SQLite::SelectStatement.new(select_clause)
  end

  # Builds a SQLite SELECT projecting the given expressions.
  def self.select(*fields : Focus::Expression | Array(Focus::Expression)) : Focus::SQLite::SelectStatement
    expressions = fields.to_a.flatten.select(Focus::Expression)
    self.select(expressions)
  end

  # Builds a SQLite SELECT projecting all columns.
  def self.select : Focus::SQLite::SelectStatement
    self.select([Focus::WildcardExpression.new.as(Focus::Expression)])
  end

  # Starts a WITH clause containing the given common table expressions.
  def self.with(*ctes : Focus::CommonTableExpression) : Focus::SQLite::WithStatement
    Focus::SQLite::WithStatement.new(ctes.to_a)
  end

  # Starts a recursive WITH clause.
  def self.with_recursive(*ctes : Focus::CommonTableExpression) : Focus::SQLite::WithStatement
    Focus::SQLite::WithStatement.new(ctes.to_a, recursive: true)
  end

  # Creates a SQLite cast expression.
  def self.cast(expression : Focus::Expression) : Focus::CastExpression
    Focus::CastExpression.new(expression)
  end

  # Evaluates the block with SQLite DSL helpers in scope.
  def self.sql(&)
    with self yield
  end
end
