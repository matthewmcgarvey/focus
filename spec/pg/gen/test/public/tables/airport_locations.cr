module Gen::Test::Public::Tables
  class AirportLocationsTable < Focus::PG::Table
    getter airport_id : Focus::IntColumn(Int32)
    getter location : Focus::PG::PostGIS::GeometryColumn

    def initialize(schema_name : String? = nil, table_name : String = "airport_locations", table_alias : String? = nil)
      @airport_id = Focus::IntColumn(Int32).new("airport_id", table_name)
      @location = Focus::PG::PostGIS::GeometryColumn.new("location", table_name)
      columns = [@airport_id, @location].select(Focus::Expression)

      super(
        schema_name: schema_name,
        table_name: table_name,
        table_alias: table_alias,
        columns: columns
      )
    end
  end

  AirportLocations = AirportLocationsTable.new
end
