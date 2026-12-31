module Focus::CLI
  # Generates Focus table definitions from a PostgreSQL or SQLite schema.
  class RunCommand < Cling::Command
    # Custom mappings are checked before the generator's built-in type mappings.
    property column_type_mappings = [] of Focus::Generator::ColumnTypeMapping

    def initialize(
      @supported_source : String? = nil,
      &@generate : (String, String, String, String, Array(Focus::Generator::ColumnTypeMapping)) -> Nil
    )
      super()
    end

    def setup : Nil
      @name = "run"
      @description = "Generates Focus classes from your database"

      add_option 'h', "help", description: "sends help information"
      unless @supported_source
        add_option 's', "source", description: "postgres, sqlite", type: :single, required: true
      end
      add_option 'd', "db", description: "database url", type: :single, required: true
      add_option 'o', "output", description: "output dir", type: :single, default: "./gen"
      add_option "schema", description: "database schema", type: :single, default: "public"
    end

    def pre_run(arguments : Cling::Arguments, options : Cling::Options) : Nil
      if options.has? "help"
        puts help_template # generated using Cling::Formatter
        exit_program 0     # exit code 0 for successful
      end
    end

    def run(arguments : Cling::Arguments, options : Cling::Options) : Nil
      source = @supported_source || options.get("source").as_s
      db_url = options.get("db").as_s
      output_dir = options.get("output").as_s
      schema = options.get("schema").as_s

      @generate.call(source, db_url, output_dir, schema, column_type_mappings)
    end
  end
end
