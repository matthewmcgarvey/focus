require "../../../focus/pg"
require "../../generator/column_type_mapping"
require "postgis"

# PostGIS expressions, column types, and DSL helpers for PostgreSQL.
module Focus::PG::PostGIS
  # Base expression for PostGIS geometry and geography values.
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

  # A PostGIS geometry expression.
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

  # A PostGIS geography expression.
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

  class GeometryLiteral < GeometryExpression
    getter value : ::PostGIS::Geometry
    getter srid : UInt32?

    def initialize(@value : ::PostGIS::Geometry, @srid : UInt32? = nil)
      parameters = [Focus::StringLiteral.new(value.to_wkt)] of Focus::Expression
      parameters << Focus::IntLiteral(Int32).new(srid.to_i32) if srid
      super(Focus::FunctionExpression.new("ST_GeomFromText", parameters))
    end
  end

  class GeographyLiteral < GeographyExpression
    getter value : ::PostGIS::Geometry
    getter srid : UInt32?

    def initialize(@value : ::PostGIS::Geometry, @srid : UInt32? = nil)
      wkt = srid ? "SRID=#{srid};#{value.to_wkt}" : value.to_wkt
      super(Focus::FunctionExpression.new("ST_GeogFromText", [Focus::StringLiteral.new(wkt)] of Focus::Expression))
    end
  end
end

require "./postgis/dsl"

module Focus::PG::PostGIS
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
