require "../pg_spec_helper"

describe Focus::PG::PostGIS do
  it "provides generator mappings for geometry and geography" do
    mappings = Focus::PG::PostGIS.column_type_mappings

    geometry = mappings.find! { |mapping| mapping.sql_type == "geometry" }
    geometry.column_type.should eq("Focus::PG::PostGIS::GeometryColumn")
    geometry.array_element_type.should eq("Focus::PG::PostGIS::GeometryExpression")

    geography = mappings.find! { |mapping| mapping.sql_type == "geography" }
    geography.column_type.should eq("Focus::PG::PostGIS::GeographyColumn")
    geography.array_element_type.should eq("Focus::PG::PostGIS::GeographyExpression")
  end

  it "formats PostGIS columns as regular qualified identifiers" do
    column = Focus::PG::PostGIS::GeometryColumn.new("location", "places")
    visitor = Focus::PG::Formatter.new
    column.accept(visitor)

    visitor.to_sql.should eq("places.location")
  end

  it "queries airport locations through the generated table" do
    x = Focus::FloatExpression(Float64).new(
      Focus::FunctionExpression.new("ST_X", [AirportLocations.location] of Focus::Expression)
    )
    y = Focus::FloatExpression(Float64).new(
      Focus::FunctionExpression.new("ST_Y", [AirportLocations.location] of Focus::Expression)
    )
    query = AirportLocations.select(AirportLocations.airport_id, x, y)
      .where(AirportLocations.airport_id.eq(Focus::PG.int32(1)))

    query.to_sql.should eq(formatted(<<-SQL))
      SELECT airport_locations.airport_id, ST_X(airport_locations.location), ST_Y(airport_locations.location)
      FROM airport_locations
      WHERE airport_locations.airport_id = $1
    SQL

    result = query.query_one(PG_DATABASE, as: {Int32, Float64, Float64})
    result[0].should eq(1)
    (result[1] + 122.379).abs.should be < 0.000001
    (result[2] - 37.6213).abs.should be < 0.000001
  end

  it "updates an airport location through the generated table" do
    in_transaction do |connection|
      geometry = Focus::FunctionExpression.new(
        "ST_GeomFromText",
        [Focus::PG.string("POINT(-73.99 40.7)"), Focus::PG.int32(4326)] of Focus::Expression
      )
      update = AirportLocations.update
        .set(AirportLocations.location, geometry)
        .where(AirportLocations.airport_id.eq(Focus::PG.int32(1)))

      update.to_sql.should eq("UPDATE airport_locations SET location = ST_GeomFromText($1, $2) WHERE airport_locations.airport_id = $3")
      update.exec(connection)

      result = AirportLocations.select(AirportLocations.location)
        .where(AirportLocations.airport_id.eq(Focus::PG.int32(1)))
        .query_one(connection, as: PostGIS::Point2D)

      (result.x + 73.99).abs.should be < 0.000001
      (result.y - 40.7).abs.should be < 0.000001
    end
  end
end
