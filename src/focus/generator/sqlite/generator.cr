# Reads SQLite schema metadata and generates Crystal table definitions.
class Focus::SQLite::Generator
  def self.from_url(url : String, dest_dir : String, template : Focus::Generator::Template) : self
    uri = URI.parse(url)
    base_name = (uri.path.presence || uri.host || "")
    db_name = base_name.split('/').last.rstrip(".db")

    new(
      db: DB.open(url),
      dest_dir: File.join(dest_dir, db_name),
      db_name: db_name,
      template: template
    )
  end

  private getter db : Focus::DBConn
  private getter dest_dir : String
  private getter db_name : String
  private getter template : Focus::Generator::Template

  def initialize(@db : Focus::DBConn, @dest_dir : String, @db_name : String, @template : Focus::Generator::Template)
  end

  def generate
    query_set = Focus::SQLite::QuerySet.new(db)
    schema_metadata = query_set.get_schema
    template.process_schema(dest_dir, db_name, schema_metadata)
  end
end
