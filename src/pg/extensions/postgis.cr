require "../../pg"
require "../../generator/column_type_mapping"
require "postgis"

module Focus::PG::PostGIS
  abstract class SpatialExpression < Focus::Expression
    getter inner : Focus::Expression?

    def initialize(@inner : Focus::Expression? = nil)
    end

    def accept(visitor : Focus::SqlVisitor) : Nil
      if inner = @inner
        inner.accept(visitor)
      else
        raise "spatial expression has no inner expression"
      end
    end
  end

  class GeometryExpression < SpatialExpression
  end

  class GeometryColumn < GeometryExpression
    include Focus::Column

    def initialize(@column_name : String, @table_name : String? = nil)
    end

    def accept(visitor : Focus::SqlVisitor) : Nil
      visitor.visit_column(self)
    end
  end

  class GeographyExpression < SpatialExpression
  end

  class GeographyColumn < GeographyExpression
    include Focus::Column

    def initialize(@column_name : String, @table_name : String? = nil)
    end

    def accept(visitor : Focus::SqlVisitor) : Nil
      visitor.visit_column(self)
    end
  end

  module Dsl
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

  extend Dsl

  def self.column_type_mappings : Array(Focus::Generator::ColumnTypeMapping)
    [
      Focus::Generator::ColumnTypeMapping.new(
        sql_type: "geometry",
        column_type: "Focus::PG::PostGIS::GeometryColumn",
        array_element_type: "Focus::PG::PostGIS::GeometryExpression"
      ),
      Focus::Generator::ColumnTypeMapping.new(
        sql_type: "geography",
        column_type: "Focus::PG::PostGIS::GeographyColumn",
        array_element_type: "Focus::PG::PostGIS::GeographyExpression"
      ),
    ]
  end
end
