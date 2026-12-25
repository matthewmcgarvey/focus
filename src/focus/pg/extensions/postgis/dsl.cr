module Focus::PG::PostGIS
  # PostGIS constructors and spatial functions.
  module Dsl
    def geometry(value : ::PostGIS::Point2D) : GeometryLiteral
      GeometryLiteral.new(value, value.srid)
    end

    def geometry(value : ::PostGIS::Point3D) : GeometryLiteral
      GeometryLiteral.new(value, value.srid)
    end

    def geometry(value : ::PostGIS::Geometry, srid : UInt32? = nil) : GeometryLiteral
      GeometryLiteral.new(value, srid)
    end

    def geography(value : ::PostGIS::Point2D) : GeographyLiteral
      GeographyLiteral.new(value, value.srid)
    end

    def geography(value : ::PostGIS::Point3D) : GeographyLiteral
      GeographyLiteral.new(value, value.srid)
    end

    def geography(value : ::PostGIS::Geometry, srid : UInt32? = nil) : GeographyLiteral
      GeographyLiteral.new(value, srid)
    end

    def st_geom_from_text(wkt : Focus::StringExpression) : GeometryExpression
      function = Focus::FunctionExpression.new("ST_GeomFromText", [wkt] of Focus::Expression)
      GeometryExpression.new(function)
    end

    def st_geom_from_text(wkt : Focus::StringExpression, srid : Focus::IntExpression(Int32)) : GeometryExpression
      function = Focus::FunctionExpression.new("ST_GeomFromText", [wkt, srid] of Focus::Expression)
      GeometryExpression.new(function)
    end

    def st_geog_from_text(wkt : Focus::StringExpression) : GeographyExpression
      function = Focus::FunctionExpression.new("ST_GeogFromText", [wkt] of Focus::Expression)
      GeographyExpression.new(function)
    end

    def st_geog_from_text(wkt : Focus::StringExpression, srid : Focus::IntExpression(Int32)) : GeographyExpression
      function = Focus::FunctionExpression.new("ST_GeogFromText", [wkt, srid] of Focus::Expression)
      GeographyExpression.new(function)
    end

    def st_make_point(x : Focus::NumericExpression, y : Focus::NumericExpression) : GeometryExpression
      function = Focus::FunctionExpression.new("ST_MakePoint", [x, y] of Focus::Expression)
      GeometryExpression.new(function)
    end

    def st_set_srid(geometry : GeometryExpression, srid : Focus::IntExpression(Int32)) : GeometryExpression
      function = Focus::FunctionExpression.new("ST_SetSRID", [geometry, srid] of Focus::Expression)
      GeometryExpression.new(function)
    end

    def st_x(geometry : GeometryExpression) : Focus::FloatExpression(Float64)
      function = Focus::FunctionExpression.new("ST_X", [geometry] of Focus::Expression)
      Focus::FloatExpression(Float64).new(function)
    end

    def st_y(geometry : GeometryExpression) : Focus::FloatExpression(Float64)
      function = Focus::FunctionExpression.new("ST_Y", [geometry] of Focus::Expression)
      Focus::FloatExpression(Float64).new(function)
    end

    def st_as_text(spatial : SpatialExpression) : Focus::StringExpression
      function = Focus::FunctionExpression.new("ST_AsText", [spatial] of Focus::Expression)
      Focus::StringExpression.new(function)
    end

    def st_intersects(left : GeometryExpression, right : GeometryExpression) : Focus::BoolExpression
      function = Focus::FunctionExpression.new("ST_Intersects", [left, right] of Focus::Expression)
      Focus::BoolExpression.new(function)
    end

    def st_intersects(left : GeographyExpression, right : GeographyExpression) : Focus::BoolExpression
      function = Focus::FunctionExpression.new("ST_Intersects", [left, right] of Focus::Expression)
      Focus::BoolExpression.new(function)
    end

    def st_distance(left : GeometryExpression, right : GeometryExpression) : Focus::FloatExpression(Float64)
      function = Focus::FunctionExpression.new("ST_Distance", [left, right] of Focus::Expression)
      Focus::FloatExpression(Float64).new(function)
    end

    def st_distance(left : GeographyExpression, right : GeographyExpression) : Focus::FloatExpression(Float64)
      function = Focus::FunctionExpression.new("ST_Distance", [left, right] of Focus::Expression)
      Focus::FloatExpression(Float64).new(function)
    end
  end
end
