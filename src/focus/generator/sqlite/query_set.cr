class Focus::SQLite::QuerySet < Focus::Generator::QuerySet
  getter db : Focus::DBConn

  def initialize(@db)
  end

  def get_schema : Focus::Generator::Metadata::Schema
    tables_metadata = get_tables_metadata(Focus::Generator::QuerySet::TableType::BaseTable)
    views_metadata = get_tables_metadata(Focus::Generator::QuerySet::TableType::ViewTable)
    Focus::Generator::Metadata::Schema.new(nil, tables_metadata, views_metadata, [] of Focus::Generator::Metadata::Enum)
  end

  # table_type can be "table" or "view"
  def get_tables_metadata(table_type : Focus::Generator::QuerySet::TableType) : Array(Focus::Generator::Metadata::Table)
    query = <<-SQL
      SELECT name
      FROM sqlite_master
      WHERE type=? AND name != 'sqlite_sequence'
      ORDER BY name;
    SQL

    table_type_str = case table_type
                     when .base_table?
                       "table"
                     when .view_table?
                       "view"
                     end

    table_names = db.query_all(query, args: [table_type_str], as: String)
    tables = table_names.map { |table_name| Focus::Generator::Metadata::Table.new(table_name) }

    tables.each do |table|
      table.columns = get_table_columns_metadata(db, table.name)
    end

    tables
  end

  def get_table_columns_metadata(db : Focus::DBConn, table_name : String) : Array(Focus::Generator::Metadata::Column)
    query = "SELECT * FROM pragma_table_xinfo(?);"
    result_type = {
      cid:        Int32,
      name:       String,
      type:       String,
      not_null:   Int32,
      dflt_value: String?,
      pk:         Int32,
      hidden:     Int32,
    }
    results = db.query_all(query, args: [table_name], as: result_type)

    results.map do |result|
      column_type = result[:type].split("(").first.strip
      is_generated = result[:hidden] == 2 || result[:hidden] == 3
      has_default = !result[:dflt_value].nil?

      data_type = Focus::Generator::Metadata::Column::DataType.new(
        name: column_type,
        kind: "base",
        is_unsigned: false
      )

      Focus::Generator::Metadata::Column.new(
        name: result[:name],
        is_primary_key: result[:pk] != 0,
        is_nullable: result[:not_null] != 1,
        is_generated: is_generated,
        has_default: has_default,
        data_type: data_type
      )
    end
  end
end
