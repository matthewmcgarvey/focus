require "file_utils"
require "ecr"
require "./templates/table_template"
require "./templates/enum_template"

module Focus::Generator
  class Template
    # Creates a template configured for a dialect and optional type mappings.
    def self.dialect(
      dialect : Focus::Dialect,
      column_type_mappings : Array(Focus::Generator::ColumnTypeMapping) = [] of Focus::Generator::ColumnTypeMapping,
    ) : Template
      new(dialect, column_type_mappings)
    end

    getter dialect : Focus::Dialect
    getter column_type_mappings : Array(Focus::Generator::ColumnTypeMapping)

    def initialize(
      @dialect : Focus::Dialect,
      @column_type_mappings : Array(Focus::Generator::ColumnTypeMapping) = [] of Focus::Generator::ColumnTypeMapping,
    )
    end

    # Generates source files in `dest_dir`, replacing that schema's existing
    # generated output.
    def process_schema(dest_dir : String, db_name : String, schema : Focus::Generator::Metadata::Schema)
      if schema.empty?
        puts "Nothing found to generate. Exiting..."
        return
      end

      schema_name = schema.name
      schema_path = schema_name ? File.join(dest_dir, schema_name) : dest_dir

      puts "Destination directory: #{schema_path}"
      puts "Cleaning up destination directory..."

      FileUtils.rm_rf(schema_path)

      module_name = ["Gen", db_name.camelcase, schema.name.try(&.camelcase)].compact.join("::")
      generate_table_models("tables", schema_path, module_name, schema.name, schema.tables_metadata)
      generate_table_models("views", schema_path, module_name, schema.name, schema.views_metadata)
      generate_enum_models(schema_path, module_name, schema.name, schema.enums_metadata)
    end

    private def generate_table_models(name : String, schema_path : String, module_name : String, schema_name : String?, tables : Array(Focus::Generator::Metadata::Table))
      return if tables.empty?

      puts "Generating #{name}"

      tables.each do |table|
        FileUtils.mkdir_p(File.join(schema_path, name))
        file_path = File.join(schema_path, name, "#{table.name}.cr")
        FileUtils.touch(file_path)

        table_templ = Focus::Generator::Templates::TableTemplate.new(module_name, name.capitalize, schema_name, dialect, table, column_type_mappings)
        File.open(file_path, "w") do |file|
          table_templ.to_s(file)
        end
      end
    end

    private def generate_enum_models(schema_path : String, module_name : String, schema_name : String?, enums : Array(Focus::Generator::Metadata::Enum))
      return if enums.empty?

      puts "Generating enums"

      enums.each do |enum_metadata|
        FileUtils.mkdir_p(File.join(schema_path, "enums"))
        file_path = File.join(schema_path, "enums", "#{enum_metadata.name}.cr")
        FileUtils.touch(file_path)

        enum_templ = Focus::Generator::Templates::EnumTemplate.new(module_name, dialect, enum_metadata)
        File.open(file_path, "w") do |file|
          enum_templ.to_s(file)
        end
      end
    end
  end
end
