require "../column_type_mapping"

module Focus::Generator
  module Templates
    class TableTemplate
      getter module_name : String
      getter table_type_module_name : String
      getter dialect : Focus::Dialect
      getter table_name : String
      getter title_name : String
      getter columns : Array(ColumnTemplate)

      def initialize(
        @module_name : String,
        @table_type_module_name : String,
        @schema_name : String?,
        @dialect : Focus::Dialect,
        table : Focus::Generator::Metadata::Table,
        @column_type_mappings : Array(Focus::Generator::ColumnTypeMapping) = [] of Focus::Generator::ColumnTypeMapping,
      )
        @table_name = table.name
        @title_name = table.name.camelcase
        @columns = table.columns.try(&.map { |column| ColumnTemplate.new(dialect, column, @column_type_mappings) }) || [] of ColumnTemplate
      end

      def schema_name_str : String
        case @schema_name
        when nil, "public" then "nil"
        else                    %["#{@schema_name}"]
        end
      end

      class ColumnTemplate
        BUILT_IN_COLUMN_TYPES = {
          "BOOLEAN"                     => {"Focus::BoolColumn", "Focus::BoolExpression"},
          "BOOL"                        => {"Focus::BoolColumn", "Focus::BoolExpression"},
          "INTEGER"                     => {"Focus::IntColumn(Int32)", "Focus::IntExpression(Int32)"},
          "INT4"                        => {"Focus::IntColumn(Int32)", "Focus::IntExpression(Int32)"},
          "INT8"                        => {"Focus::IntColumn(Int64)", "Focus::IntExpression(Int64)"},
          "NUMERIC"                     => {"Focus::FloatColumn(Float64)", "Focus::FloatExpression(Float64)"},
          "DECIMAL"                     => {"Focus::FloatColumn(Float64)", "Focus::FloatExpression(Float64)"},
          "DOUBLE PRECISION"            => {"Focus::FloatColumn(Float64)", "Focus::FloatExpression(Float64)"},
          "FLOAT"                       => {"Focus::FloatColumn(Float64)", "Focus::FloatExpression(Float64)"},
          "FLOAT8"                      => {"Focus::FloatColumn(Float64)", "Focus::FloatExpression(Float64)"},
          "REAL"                        => {"Focus::FloatColumn(Float32)", "Focus::FloatExpression(Float32)"},
          "FLOAT4"                      => {"Focus::FloatColumn(Float32)", "Focus::FloatExpression(Float32)"},
          "TEXT"                        => {"Focus::StringColumn", "Focus::StringExpression"},
          "VARCHAR"                     => {"Focus::StringColumn", "Focus::StringExpression"},
          "DATE"                        => {"Focus::DateColumn", "Focus::DateExpression"},
          "TIMESTAMP"                   => {"Focus::TimestampColumn", "Focus::TimestampExpression"},
          "TIMESTAMP WITHOUT TIME ZONE" => {"Focus::TimestampColumn", "Focus::TimestampExpression"},
          "TIMESTAMPTZ"                 => {"Focus::TimestampTzColumn", "Focus::TimestampTzExpression"},
          "TIMESTAMP WITH TIME ZONE"    => {"Focus::TimestampTzColumn", "Focus::TimestampTzExpression"},
          "TIME"                        => {"Focus::TimeColumn", "Focus::TimeExpression"},
          "TIME WITHOUT TIME ZONE"      => {"Focus::TimeColumn", "Focus::TimeExpression"},
          "JSONB"                       => {"Focus::JsonbColumn", "Focus::JsonbExpression"},
        }

        getter dialect : Focus::Dialect
        getter name : String
        getter column_type : String

        def initialize(
          @dialect : Focus::Dialect,
          column : Focus::Generator::Metadata::Column,
          column_type_mappings : Array(Focus::Generator::ColumnTypeMapping) = [] of Focus::Generator::ColumnTypeMapping,
        )
          @name = column.name
          @column_type = to_column_type(column.data_type, column_type_mappings)
        end

        private def to_column_type(
          data_type : Focus::Generator::Metadata::Column::DataType,
          column_type_mappings : Array(Focus::Generator::ColumnTypeMapping),
        ) : String
          mapping = column_type_mappings.find(&.matches?(data_type)) || built_in_mapping(data_type)
          if data_type.array?
            expression_type = mapping.array_element_type || raise ArgumentError.new(
              "No array expression type configured for database type #{data_type.name}"
            )
            "Focus::ArrayColumn(#{expression_type})"
          else
            mapping.column_type
          end
        end

        private def built_in_mapping(data_type : Focus::Generator::Metadata::Column::DataType) : Focus::Generator::ColumnTypeMapping
          if data_type.enum?
            return string_mapping(data_type.name)
          end

          if types = BUILT_IN_COLUMN_TYPES[data_type.name.upcase]?
            Focus::Generator::ColumnTypeMapping.new(data_type.name, types[0], types[1])
          else
            puts "unhandled type #{data_type.name}. defaulting to string"
            string_mapping(data_type.name)
          end
        end

        private def string_mapping(name : String) : Focus::Generator::ColumnTypeMapping
          Focus::Generator::ColumnTypeMapping.new(name, "Focus::StringColumn", "Focus::StringExpression")
        end
      end

      ECR.def_to_s "#{__DIR__}/table_template.ecr"
    end
  end
end
