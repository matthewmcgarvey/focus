# Columns handled by the shared SQL formatter.
module Focus::SqlFormatting
  module Columns
    def visit_column(column : Focus::Column) : Nil
      if subquery = column.subquery
        write_identifier(subquery.alias)
        write "."
      elsif table_name = column.table_name
        write_identifier(table_name)
        write "."
      end
      write_identifier(column.column_name)
      write " "
    end
  end
end
