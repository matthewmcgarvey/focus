require "db"
require "json"
require "./focus/core"

module Focus
  VERSION = "0.1.0"

  alias DBConn = DB::Database | DB::Connection
end
