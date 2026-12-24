module Gen::Test::Public::Tables
  class SpatialRefSysTable < Focus::PG::Table
    getter srid : Focus::IntColumn(Int32)
    getter auth_name : Focus::StringColumn
    getter auth_srid : Focus::IntColumn(Int32)
    getter srtext : Focus::StringColumn
    getter proj4text : Focus::StringColumn

    def initialize(schema_name : String? = nil, table_name : String = "spatial_ref_sys", table_alias : String? = nil)
      @srid = Focus::IntColumn(Int32).new("srid", table_name)
      @auth_name = Focus::StringColumn.new("auth_name", table_name)
      @auth_srid = Focus::IntColumn(Int32).new("auth_srid", table_name)
      @srtext = Focus::StringColumn.new("srtext", table_name)
      @proj4text = Focus::StringColumn.new("proj4text", table_name)
      columns = [@srid, @auth_name, @auth_srid, @srtext, @proj4text].select(Focus::Expression)

      super(
        schema_name: schema_name,
        table_name: table_name,
        table_alias: table_alias,
        columns: columns
      )
    end
  end

  SpatialRefSys = SpatialRefSysTable.new
end
