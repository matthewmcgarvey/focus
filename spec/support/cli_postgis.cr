require "cling"
require "../../src/focus"
require "../../src/focus/pg"
require "../../src/focus/sqlite"
require "../../src/focus/generator/**"
require "../../src/focus/pg/extensions/postgis"
require "../../src/focus/cli/main_command"
require "../../src/focus/cli/run_command"

main = Focus::CLI::MainCommand.new
run_command = Focus::CLI::RunCommand.new
run_command.column_type_mappings.concat(Focus::PG::PostGIS.column_type_mappings)
main.add_command(run_command)
main.execute ARGV
