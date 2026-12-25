require "db"
require "json"
require "./focus/core"

# A typed SQL query builder for PostgreSQL and SQLite.
#
# Require `focus/pg` or `focus/sqlite` to load a dialect, or require `focus` to
# use the dialect-independent expression and query types.
module Focus
  VERSION = "0.1.0"

  alias DBConn = DB::Database | DB::Connection
end
