require "cling"
require "./focus/generator"
require "./focus/cli/main_command"
require "./focus/cli/run_command"

main = Focus::CLI::MainCommand.new
main.add_command(Focus::CLI::RunCommand.new do |source, db_url, output_dir, schema, column_type_mappings|
  case source
  when "postgres"
    dialect = Focus::PG::Dialect.new
    template = Focus::Generator::Template.dialect(dialect, column_type_mappings)
    generator = Focus::PG::Generator.from_url(
      url: db_url,
      dest_dir: output_dir,
      template: template,
      schema: schema
    )
    generator.generate
  when "sqlite"
    dialect = Focus::SQLite::Dialect.new
    template = Focus::Generator::Template.dialect(dialect, column_type_mappings)
    generator = Focus::SQLite::Generator.from_url(
      url: db_url,
      dest_dir: output_dir,
      template: template
    )
    generator.generate
  else
    STDERR.puts "Invalid source '#{source}'"
    exit 1
  end
end)
main.execute ARGV
