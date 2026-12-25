require "cling"
require "./focus"
require "./focus/pg"
require "./focus/sqlite"
require "./focus/generator/**"
require "./focus/cli/*"

main = Focus::CLI::MainCommand.new
main.add_command(Focus::CLI::RunCommand.new)
main.execute ARGV
