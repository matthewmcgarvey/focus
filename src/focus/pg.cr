require "../focus"
require "pg"
require "uuid"

# PostgreSQL dialect primitives and statement implementations.
require "./pg/sql/dialect"
require "./pg/sql/formatter"
require "./pg/statements/statement"
require "./pg/columns/system_columns"
require "./pg/tables/table"
require "./pg/dsl/set_operators"
require "./pg/statements/delete_statement"
require "./pg/statements/explain_statement"
require "./pg/statements/insert_statement"
require "./pg/statements/lock_statement"
require "./pg/statements/select_statement"
require "./pg/statements/set_statement"
require "./pg/statements/update_statement"
require "./pg/statements/with_statement"

# PostgreSQL expressions and DSL helpers.
require "./pg/expressions/array_access_expression"
require "./pg/expressions/cast_expression"
require "./pg/expressions/full_text_search_expression"
require "./pg/dsl/advisory_lock_functions"
require "./pg/dsl/aggregation"
require "./pg/dsl/array_functions"
require "./pg/dsl/array_types"
require "./pg/dsl/columns"
require "./pg/dsl/full_text_search"
require "./pg/dsl/table_functions"
require "./pg/dsl/time_functions"
require "./pg/dsl/types"
require "./pg/dsl/uuid_functions"

# PostgreSQL dialect API.
#
# Requiring `focus/pg` adds PostgreSQL tables, statements, formatters, and DSL
# helpers to Focus.
module Focus::PG
  extend Focus::Dsl::Aggregation
  extend Focus::Dsl::Columns
  extend Focus::Dsl::Types
  extend Focus::Dsl::MathFunctions
  extend Focus::Dsl::StringFunctions
  extend Focus::Dsl::ConditionalFunctions
  extend Focus::Dsl::WhereHelpers
  extend Focus::Dsl::WindowFunctions
  extend Focus::Dsl::TimeFunctions
  extend Focus::PG::Dsl::TableFunctions
  extend Focus::PG::Dsl::Types
  extend Focus::PG::Dsl::ArrayTypes
  extend Focus::PG::Dsl::ArrayFunctions
  extend Focus::PG::Dsl::FullTextSearch
  extend Focus::PG::Dsl::TimeFunctions
  extend Focus::PG::Dsl::UuidFunctions
  extend Focus::PG::Dsl::AdvisoryLockFunctions
  extend Focus::PG::Dsl::Columns
  extend Focus::PG::Dsl::Aggregation

  # Builds a PostgreSQL SELECT projecting the given expressions.
  def self.select(expressions : Array(Focus::Expression)) : Focus::PG::SelectStatement
    select_clause = Focus::SelectClause.new(expressions.select(Focus::Expression))
    Focus::PG::SelectStatement.new(select_clause)
  end

  # Builds a PostgreSQL SELECT projecting the given expressions.
  def self.select(*fields : Focus::Expression | Array(Focus::Expression)) : Focus::PG::SelectStatement
    expressions = fields.to_a.flatten.select(Focus::Expression)
    self.select(expressions)
  end

  # Builds a PostgreSQL SELECT projecting all columns.
  def self.select : Focus::PG::SelectStatement
    self.select([Focus::WildcardExpression.new.as(Focus::Expression)])
  end

  # Starts a WITH clause containing the given common table expressions.
  def self.with(*ctes : Focus::CommonTableExpression) : Focus::PG::WithStatement
    Focus::PG::WithStatement.new(ctes.to_a)
  end

  # Starts a recursive WITH clause.
  def self.with_recursive(*ctes : Focus::CommonTableExpression) : Focus::PG::WithStatement
    Focus::PG::WithStatement.new(ctes.to_a, recursive: true)
  end

  # Marks a query as a lateral relation with the given alias.
  def self.lateral(statement : Focus::SelectStatement | Focus::SetStatement, alias_name : String) : Focus::LateralTable
    Focus::LateralTable.new(statement, alias_name)
  end

  # Creates a PostgreSQL cast expression.
  def self.cast(expression : Focus::Expression) : Focus::PG::CastExpression
    Focus::PG::CastExpression.new(expression)
  end

  # Evaluates the block with PostgreSQL DSL helpers in scope.
  def self.sql(&)
    with self yield
  end
end
