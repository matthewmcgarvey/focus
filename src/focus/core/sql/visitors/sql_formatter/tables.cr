# Tables handled by the shared SQL formatter.
module Focus::SqlFormatting
  module Tables
    def visit_table(table : Focus::CommonTableExpression) : Nil
      if statement_type == Focus::SqlFormatter::StatementType::WITH_STMT_TYPE
        write_identifier table.alias
        write " AS "
        wrap_in_parens { table.statement.accept(self) }
      else
        write_identifier table.alias
        write " "
      end
    end

    def visit_table(table : Focus::SelectTable) : Nil
      wrap_in_parens { table.statement.accept(self) }
      write_identifier table.alias
      write " "
    end

    def visit_table(table : Focus::LateralTable) : Nil
      write "LATERAL "
      wrap_in_parens { table.statement.accept(self) }
      write_identifier table.alias
      write " "
    end

    def visit_table(table : Focus::TableFunction) : Nil
      table.name.split('.').each_with_index do |identifier, index|
        write "." if index > 0
        write_identifier(identifier)
      end
      write "("
      visit_list(table.arguments)
      remove_last_blank unless table.arguments.empty?
      write ") "
      if table_alias = table.table_alias
        write "AS "
        write_identifier(table_alias)
        write " "
      end
    end

    def visit_table(table : Focus::JoinTable) : Nil
      table.lhs.accept(self)

      case table.join_type
      when Focus::JoinTable::JoinType::INNER
        write "INNER JOIN "
      when Focus::JoinTable::JoinType::LEFT
        write "LEFT JOIN "
      when Focus::JoinTable::JoinType::RIGHT
        write "RIGHT JOIN "
      when Focus::JoinTable::JoinType::FULL
        write "FULL OUTER JOIN "
      when Focus::JoinTable::JoinType::CROSS
        write "CROSS JOIN "
      end

      table.rhs.accept(self)
      if using_columns = table.using_columns
        write "USING "
        wrap_in_parens { visit_list(using_columns) }
      elsif condition = table.condition
        write "ON "
        render_unwrapped(condition)
      end
    end

    def visit_table(table : Focus::Table) : Nil
      if schema_name = table.schema_name
        write_identifier(schema_name)
        write "."
      end
      write_identifier(table.table_name)
      write " "
      if table_alias = table.table_alias
        write_identifier(table_alias)
        write " "
      end
    end

    def visit_table(table : Focus::SerializableTable) : Nil
      raise "shouldn't get here. implement #{table.class} handling"
    end
  end
end
