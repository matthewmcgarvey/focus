require "./metadata/column"

module Focus::Generator
  # Maps a database type name to the fully qualified Crystal types used in generated tables.
  # For array columns, array_element_type is the expression type wrapped by Focus::ArrayColumn.
  struct ColumnTypeMapping
    getter sql_type : String
    getter column_type : String
    getter array_element_type : String?

    def initialize(@sql_type : String, @column_type : String, @array_element_type : String? = nil)
    end

    def matches?(data_type : Focus::Metadata::Column::DataType) : Bool
      sql_type.upcase == data_type.name.upcase
    end
  end
end
