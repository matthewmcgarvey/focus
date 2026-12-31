require "cling"
require "./focus/generator/sqlite"
require "./focus/cli/main_command"
require "./focus/cli/run_command"

main = Focus::CLI::MainCommand.new
main.add_command(Focus::CLI::RunCommand.new("sqlite") do |_source, db_url, output_dir, _schema, column_type_mappings|
  dialect = Focus::SQLite::Dialect.new
  template = Focus::Generator::Template.dialect(dialect, column_type_mappings)
  generator = Focus::SQLite::Generator.from_url(
    url: db_url,
    dest_dir: output_dir,
    template: template
  )
  generator.generate
end)
main.execute ARGV
