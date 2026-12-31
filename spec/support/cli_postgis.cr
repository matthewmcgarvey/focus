require "cling"
require "../../src/focus"
require "../../src/focus/generator/pg"
require "../../src/focus/pg/extensions/postgis"
require "../../src/focus/cli/main_command"
require "../../src/focus/cli/run_command"

main = Focus::CLI::MainCommand.new
run_command = Focus::CLI::RunCommand.new("postgres") do |_source, db_url, output_dir, schema, column_type_mappings|
  dialect = Focus::PG::Dialect.new
  template = Focus::Generator::Template.dialect(dialect, column_type_mappings)
  generator = Focus::PG::Generator.from_url(
    url: db_url,
    dest_dir: output_dir,
    template: template,
    schema: schema
  )
  generator.generate
end
run_command.column_type_mappings.concat(Focus::PG::PostGIS.column_type_mappings)
main.add_command(run_command)
main.execute ARGV
