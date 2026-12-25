require "cling"
require "./focus"
require "./focus/pg"
require "./focus/sqlite"
require "./focus/generator/**"
require "./cli/*"

main = MainCommand.new
main.add_command(RunCommand.new)
main.execute ARGV
