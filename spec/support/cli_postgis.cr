require "cling"
require "../../src/focus"
require "../../src/focus/pg"
require "../../src/focus/sqlite"
require "../../src/focus/generator/**"
require "../../src/focus/pg/extensions/postgis"
require "../../src/cli/main_command"
require "../../src/cli/run_command"

main = MainCommand.new
run_command = RunCommand.new
run_command.column_type_mappings.concat(Focus::PG::PostGIS.column_type_mappings)
main.add_command(run_command)
main.execute ARGV
