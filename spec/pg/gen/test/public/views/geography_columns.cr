module Gen::Test::Public::Views
  class GeographyColumnsTable < Focus::PG::Table
    getter f_table_catalog : Focus::StringColumn
    getter f_table_schema : Focus::StringColumn
    getter f_table_name : Focus::StringColumn
    getter f_geography_column : Focus::StringColumn
    getter coord_dimension : Focus::IntColumn(Int32)
    getter srid : Focus::IntColumn(Int32)
    getter type : Focus::StringColumn

    def initialize(schema_name : String? = nil, table_name : String = "geography_columns", table_alias : String? = nil)
      @f_table_catalog = Focus::StringColumn.new("f_table_catalog", table_name)
      @f_table_schema = Focus::StringColumn.new("f_table_schema", table_name)
      @f_table_name = Focus::StringColumn.new("f_table_name", table_name)
      @f_geography_column = Focus::StringColumn.new("f_geography_column", table_name)
      @coord_dimension = Focus::IntColumn(Int32).new("coord_dimension", table_name)
      @srid = Focus::IntColumn(Int32).new("srid", table_name)
      @type = Focus::StringColumn.new("type", table_name)
      columns = [@f_table_catalog, @f_table_schema, @f_table_name, @f_geography_column, @coord_dimension, @srid, @type].select(Focus::Expression)

      super(
        schema_name: schema_name,
        table_name: table_name,
        table_alias: table_alias,
        columns: columns
      )
    end
  end

  GeographyColumns = GeographyColumnsTable.new
end
