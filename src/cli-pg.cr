require "cling"
require "./focus/generator/pg"
require "./focus/cli/main_command"
require "./focus/cli/run_command"

main = Focus::CLI::MainCommand.new
main.add_command(Focus::CLI::RunCommand.new("postgres") do |_source, db_url, output_dir, schema, column_type_mappings|
  dialect = Focus::PG::Dialect.new
  template = Focus::Generator::Template.dialect(dialect, column_type_mappings)
  generator = Focus::PG::Generator.from_url(
    url: db_url,
    dest_dir: output_dir,
    template: template,
    schema: schema
  )
  generator.generate
end)
main.execute ARGV
