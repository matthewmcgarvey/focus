# Reads PostgreSQL schema metadata and generates Crystal table definitions.
class Focus::PG::Generator
  # Opens the database at `url` and prepares generation for `schema`.
  def self.from_url(url : String, dest_dir : String, template : Focus::Generator::Template, schema : String) : self
    uri = URI.parse(url)
    db_name = uri.path.split('/').last

    new(
      db: DB.open(url),
      dest_dir: File.join(dest_dir, db_name),
      db_name: db_name,
      template: template,
      schema: schema
    )
  end

  private getter db : Focus::DBConn
  private getter dest_dir : String
  private getter db_name : String
  private getter template : Focus::Generator::Template
  private getter schema : String

  def initialize(@db : Focus::DBConn, @dest_dir : String, @db_name : String, @template : Focus::Generator::Template, @schema : String)
  end

  # Generates source files from the configured PostgreSQL schema.
  def generate
    query_set = Focus::PG::QuerySet.new(db)
    schema_metadata = query_set.get_schema(schema)
    template.process_schema(dest_dir, db_name, schema_metadata)
  end
end
