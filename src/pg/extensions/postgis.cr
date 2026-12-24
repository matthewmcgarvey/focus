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
