# Focus

Focus is a type-aware SQL query builder for Crystal. It builds SQL statements and binds values through Crystal DB drivers; it does not manage model lifecycles or schema migrations.

Table definitions are query-building metadata, separate from the Crystal structs or classes used to read results. This keeps the query API close to SQL while allowing results to be decoded into `DB::Serializable` types.

## Features

- `SELECT`, `INSERT`, `UPDATE`, and `DELETE`
- Joins, subqueries, set operations, and common table expressions, including recursive CTEs
- Aggregates, filtered and distinct aggregates, and window functions with frame clauses
- Query-plan inspection with PostgreSQL and SQLite `EXPLAIN` support
- PostgreSQL-specific features such as arrays, JSONB, and row locks; `RETURNING` is available on supported backends
- Optional PostGIS integration through [`jgaskins/postgis`](https://github.com/jgaskins/postgis) for geometry/geography expressions and decoding
- Schema-based table code generation
- Parameterized query execution through Crystal DB

## Installation

Add Focus and the driver for the database you use to `shard.yml`:

```yaml
dependencies:
  focus:
    github: matthewmcgarvey/focus
  sqlite3:
    github: crystal-lang/crystal-sqlite3
```

For PostgreSQL, use this dependency block instead:

```yaml
dependencies:
  focus:
    github: matthewmcgarvey/focus
  pg:
    github: will/crystal-pg
```

Then install dependencies:

```sh
shards install
```

The adapter entrypoint loads Focus and the matching database driver. Add the driver shard as a dependency for the backend you use.

For SQLite:

```crystal
require "focus/sqlite"
```

For PostgreSQL:

```crystal
require "focus/pg"
```

## Quick start

The following example defines a table, creates a small SQLite database, builds a query, and decodes the result into a Crystal struct:

```crystal
require "focus/sqlite"

class UsersTable < Focus::SQLite::Table
  getter id : Focus::IntColumn(Int32)
  getter name : Focus::StringColumn

  def initialize(table_name : String = "users", table_alias : String? = nil)
    @id = Focus::IntColumn(Int32).new("id", table_name)
    @name = Focus::StringColumn.new("name", table_name)
    columns = [@id, @name].select(Focus::Expression)

    super(
      schema_name: nil,
      table_name: table_name,
      table_alias: table_alias,
      columns: columns
    )
  end
end

Users = UsersTable.new

struct User
  include DB::Serializable

  property id : Int32
  property name : String
end

database = DB.open("sqlite3://./app.db")
database.exec("CREATE TABLE IF NOT EXISTS users (id INTEGER PRIMARY KEY, name TEXT NOT NULL)")
database.exec("INSERT OR REPLACE INTO users (id, name) VALUES (?, ?)", args: [42, "Ada"])

query = Users.select(Users.id, Users.name)
  .where(Users.id.eq(Focus::SQLite.int32(42)))

sql, args = query.to_sql_with_args
# sql:  "SELECT users.id, users.name FROM users WHERE users.id = ?"
# args: [42]

user = query.query_one?(database, as: User)
puts user.name if user
```

`to_sql_with_args` is useful for inspecting generated SQL. For execution, prefer the query methods (`query`, `query_all`, `query_one`, `query_one?`) and `exec`; they pass the SQL and bound arguments to the driver.

## Building statements

Use the table’s columns to build expressions. Values supplied to expressions and statements are bound as parameters rather than interpolated into SQL.

```crystal
# Select matching rows
Users.select(Users.id, Users.name)
  .where(Users.name.eq(Focus::SQLite.string("Ada")))
  .order_by(Users.id.asc)
  .query_all(database, as: User)

# Insert a row; the database assigns the primary key
Users.insert(Users.name)
  .values("Grace")
  .exec(database)

# Update and delete matching rows
Users.update
  .set(Users.name, "Ada Lovelace")
  .where(Users.id.eq(Focus::SQLite.int32(42)))
  .exec(database)

Users.delete
  .where(Users.id.eq(Focus::SQLite.int32(42)))
  .exec(database)
```

Use table and column definitions for identifiers; SQL parameters represent values, not identifiers. Avoid constructing SQL by interpolating untrusted input.

## Mapping query results

Query results can be decoded into tuples, named tuples, or `DB::Serializable` types:

```crystal
users = Users.select(Users.id, Users.name)
  .order_by(Users.id.asc)
  .query_all(database, as: {id: Int32, name: String})

user = Users.select
  .where(Users.id.eq(Focus::SQLite.int32(42)))
  .query_one?(database, as: User) # nil when no row matches

# Close the connection when the application shuts down.
database.close
```

## Generated table definitions

For an existing schema, the Focus CLI can generate typed table definitions.

```yaml
# shard.yml

targets:
  focus:
    main: lib/focus/src/cli.cr
```

```sh
shards install
shards build focus
```

Generate definitions for SQLite or PostgreSQL:

```sh
./bin/focus run --source sqlite \
  --db "sqlite3://./app.db" \
  --output ./src/db

./bin/focus run --source postgres \
  --db "postgres://user:password@localhost:5432/app_db" \
  --schema public \
  --output ./src/db
```

The CLI options are `--source` (`sqlite` or `postgres`), `--db` (connection URL), `--output` (destination directory), and `--schema` (PostgreSQL schema; defaults to `public`). Generated definitions reflect the database schema and should be regenerated rather than edited by hand.

## PostGIS

PostGIS extends PostgreSQL, so require both APIs in order:

```crystal
require "focus/pg"
require "focus/pg/extensions/postgis"
```

The bundled CLI does not include PostGIS type mappings. To generate tables with geometry or geography columns, build a custom CLI that registers the extension's mappings:

```crystal
require "cling"
require "focus"
require "focus/pg"
require "focus/sqlite"
require "focus/generator/**"
require "focus/pg/extensions/postgis"
require "focus/cli/main_command"
require "focus/cli/run_command"

main = Focus::CLI::MainCommand.new
run_command = Focus::CLI::RunCommand.new
run_command.column_type_mappings.concat(Focus::PG::PostGIS.column_type_mappings)
main.add_command(run_command)
main.execute ARGV
```

Set your shard's CLI target to this file and build it with `shards build`; use it with `--source postgres` as usual.

## Development

Run the test suite and linter from a Focus checkout:

```sh
make test
./bin/ameba
```

## Contributing

Bug reports, feature requests, and pull requests are welcome. For changes, add or update specs and run the test suite before opening a pull request.

## License

Focus is available under the [MIT License](LICENSE).

## Contributors

- [matthewmcgarvey](https://github.com/matthewmcgarvey) — creator and maintainer
