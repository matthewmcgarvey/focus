# AGENTS.md - Focus SQL Query Builder

## Project Overview

Focus is a Crystal SQL query builder for multiple databases, inspired by Kotlin's Ktorm.
Key design principle: **separate data models from database tables** - tables build queries,
results bind to any `DB::Serializable` struct/class.

**Language:** Crystal 1.22.0
**Project Type:** Library (shard) for SQL query building

## Build & Development Commands

### Install Dependencies
```bash
shards install
```

### Run All Tests
```bash
make test
```

### Run Unit Tests Only
```bash
make test-focus
```

### Run a Single Spec File
```bash
crystal spec spec/pg/select_spec.cr
```

### Run Specs for a Database
```bash
make test-sqlite   # or: crystal spec spec/sqlite/
make test-pg       # or: crystal spec spec/pg/
```

### Run Linter (Ameba)
```bash
./bin/ameba
```

### Build CLI
```bash
shards build
# or
crystal build src/cli.cr
```

### Generate API Documentation
```bash
crystal docs
```

### Generate Table Code from Schema
```bash
make gen-sqlite    # Generate SQLite tables
make gen-pg        # Generate PostgreSQL tables
make gen-all       # Generate both
```

## Project Structure

```text
src/
├── focus.cr                  # Public core-library entry point
├── cli.cr                    # CLI entry point; intentionally loads both dialects
└── focus/
    ├── core.cr               # Loads the dialect-agnostic core implementation
    ├── core/                 # Core expressions, clauses, statements, DSL, visitors
    ├── cli/                  # Focus::CLI command classes
    ├── generator/            # Schema introspection and code generation
    ├── pg.cr                 # PostgreSQL entry point (Focus::PG)
    ├── pg/                   # PostgreSQL implementation and PostGIS extension
    ├── sqlite.cr             # SQLite entry point (Focus::SQLite)
    └── sqlite/               # SQLite implementation

spec/
├── spec_helper.cr            # Core spec helper
├── focus/                    # Core unit specs, including mixed-dialect SQL specs
├── generator/                # Generator unit specs
├── pg/                       # PostgreSQL specs (database-backed specs need PG)
├── sqlite/                   # SQLite specs
├── pg_spec_helper.cr
├── sqlite_spec_helper.cr
└── support/                  # Test DB setup and CLI/PostGIS support
```

### Require boundaries

- `src/focus.cr` is the public core entry point and loads `src/focus/core.cr`.
- Core implementation files live under `src/focus/core/`. Core must not require
  PG or SQLite implementation files or their drivers.
- `src/focus/pg.cr` and `src/focus/sqlite.cr` each require the public core entry
  point, then load only their own dialect implementation and driver.
- Keep dialect-specific files out of core wildcard requires. The CLI intentionally
  loads both dialect entry points because it supports both database generators.

## Key Classes and Modules

| Class/Module | Location | Description |
|--------------|----------|-------------|
| `Focus` | `src/focus.cr` | Public core entry point; defines VERSION and DBConn alias |
| `Focus::Table` | `src/focus/core/table.cr` | Abstract base class for tables |
| `Focus::SQLite::Table` | `src/focus/sqlite/table.cr` | SQLite table class |
| `Focus::PG::Table` | `src/focus/pg/table.cr` | PostgreSQL table class |
| `Focus::Expression` | `src/focus/core/expression.cr` | Abstract base for expressions |
| `Focus::Column` | `src/focus/core/column.cr` | Module included by column types |
| `Focus::Statement` | `src/focus/core/statement.cr` | Abstract base for statements |
| `Focus::Queryable` | `src/focus/core/queryable.cr` | Module with query methods |
| `Focus::ReadableTable` | `src/focus/core/readable_table.cr` | Shared relation and query methods |
| `Focus::SqlFormatter` | `src/focus/core/visitors/sql_formatter.cr` | Core SQL formatter visitor |
| `Focus::SQLite` | `src/focus/sqlite.cr` | SQLite entry point and DSL |
| `Focus::PG` | `src/focus/pg.cr` | PostgreSQL entry point and DSL |

## Code Style Guidelines

### Formatting
- **Indentation:** 2 spaces (no tabs)
- **Line endings:** LF
- **Encoding:** UTF-8
- **Trailing newline:** Required
- **Trailing whitespace:** Not allowed

### Naming Conventions
- `snake_case` for methods and variables
- `PascalCase` for types, classes, modules
- Table classes: `{Name}Table` suffix (e.g., `EmployeesTable`)
- Table instances: Constant without suffix (e.g., `Employees = EmployeesTable.new`)
- Column classes: `{Type}Column` (e.g., `IntColumn`, `StringColumn`, `BoolColumn`, `FloatColumn`, `TimeColumn`, `DateColumn`, `ArrayColumn`, `JsonbColumn`)
- Spec files: `*_spec.cr`

### Imports/Requires
- Standard library first, then dependencies, then local files
- Use relative paths for local requires: `require "../test_base"`
- Keep wildcard requires scoped to the subsystem they load; do not use broad globs
  that make core load a dialect or driver.
- `src/focus.cr` delegates core loading to `src/focus/core.cr`; dialect entry
  points load core before their own implementation.

### Types & Type Annotations
- Use Crystal's type inference where possible
- Explicit return types on public methods
- Nilable types with `?` suffix: `String?`
- Use `getter` for read-only properties
- Use `property` for read-write properties

### Classes & Inheritance
- Use `abstract class` for base classes that shouldn't be instantiated
- Inherit from `Focus::Table` for new table types
- Include `Focus::Column` module for new column types
- Inherit from `Focus::Expression` for new expression types

### Error Handling
- Use Crystal's `raise` for runtime errors
- Use compile-time checks only where needed for type constraints
- Return `nil` for "not found" cases (e.g., `query_one?`)

### Testing Conventions
- Test framework: Crystal's built-in Spec
- Use `describe` blocks for grouping, `it` blocks for individual tests
- Use `actual.should eq(expected)` for equality checks
- Use `value.should be_nil` for nil checks
- Helper method `formatted(sql)` strips and normalizes whitespace in SQL strings
- Use `in_transaction` helper for tests that modify data (auto-rollback)

### Table Definition Pattern
```crystal
class UsersTable < Focus::SQLite::Table  # or Focus::PG::Table
  getter id : Focus::IntColumn(Int32)
  getter name : Focus::StringColumn

  def initialize(table_name : String = "users", table_alias : String? = nil)
    @id = Focus::IntColumn(Int32).new("id", table_name)
    @name = Focus::StringColumn.new("name", table_name)
    columns = [@id, @name].select(Focus::Expression)
    super(table_name, table_alias, columns)
  end
end

Users = UsersTable.new
```

### Query Building Pattern
```crystal
# SELECT
Users.select(Users.name).where(Users.id.eq(1))

# INSERT
Users.insert(Users.name).values("alice").exec(database)

# UPDATE
Users.update.set(Users.name, "bob").where(Users.id.eq(1)).exec(database)

# DELETE
Users.delete.where(Users.id.eq(1)).exec(database)

# Common Table Expression (CTE)
Users.with(
  cte_name: "active_users",
  cte_query: Users.select(Users.id).where(Users.active.eq(true))
).select(Users.name)
```

### Visitor Pattern
- SQL generation uses the visitor pattern
- `SqlFormatter` is the main visitor for SQL string generation
- Each database has its own formatter (`SQLite::Formatter`, `PG::Formatter`)
- Override `visit_expression`, `visit_clause`, `visit_statement` for custom types
- All expressions implement `accept(visitor : SqlVisitor)`

### Dialect Pattern
- Each database has a dialect class (`SQLite::Dialect`, `PG::Dialect`)
- Dialects provide the appropriate formatter for SQL generation
- Database-specific features (e.g., `iLIKE` for PostgreSQL) are in dialect modules

## Dependencies

**Runtime:**
- `db` (crystal-lang/crystal-db) ~> 0.15.0 - Database abstraction
- `cling` (devnote-dev/cling) - CLI framework

**Development:**
- `sqlite3` (crystal-lang/crystal-sqlite3) - SQLite driver
- `pg` (will/crystal-pg) - PostgreSQL driver
- `postgis` (jgaskins/postgis) - PostGIS extension support
- `ameba` (crystal-ameba/ameba) - Static code analyzer (linter)

## Important Notes

### Generated Files - Do Not Edit
Files under `spec/fixtures/pg/gen/` and `spec/fixtures/sqlite/gen/` are
**auto-generated** from database schemas. Do not edit them manually; `make gen-pg`
or `make gen-sqlite` overwrites them.

If you need a table with custom columns for testing, define the table class directly in your spec file instead.

## Design Principles

1. **Explicit APIs** - No macros are allowed; prefer direct, typed methods over DSL magic
2. **Separate models from tables** - Tables build queries, not represent data
3. **Multi-database support** - SQLite, PostgreSQL
4. **Type safety** - Leverage Crystal's type system
5. **Composable queries** - Chain methods fluently
