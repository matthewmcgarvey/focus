# Clauses handled by the shared SQL formatter.
module Focus::SqlFormatting
  module Clauses
    def visit_clause(clause : Focus::SelectClause) : Nil
      write "SELECT "
      if clause.distinct?
        write "DISTINCT "
        distinct_on_columns = clause.distinct_on_columns
        if distinct_on_columns && !distinct_on_columns.empty?
          write "ON "
          wrap_in_parens { visit_list distinct_on_columns }
        end
      end
      visit_list(clause.projections)
    end

    def visit_clause(clause : Focus::UsingClause) : Nil
      write "USING "
      clause.table.accept(self)
    end

    def visit_clause(clause : Focus::FromClause) : Nil
      write "FROM "
      clause.table.accept(self)
    end

    def visit_clause(clause : Focus::WhereClause) : Nil
      write "WHERE "
      render_unwrapped(clause.expression)
    end

    def visit_clause(clause : Focus::OrderByListClause) : Nil
      write "ORDER BY "
      visit_list clause.order_bys
    end

    def visit_clause(clause : Focus::OrderByClause) : Nil
      clause.expression.accept(self)
      case clause.order_type
      when Focus::OrderByClause::OrderType::ASCENDING
        write "ASC "
      when Focus::OrderByClause::OrderType::DESCENDING
        write "DESC "
      end
      clause.is_nulls_first.try do |nulls_first|
        write "NULLS #{nulls_first ? "FIRST" : "LAST"} "
      end
    end

    def visit_clause(clause : Focus::LimitClause) : Nil
      write "LIMIT "
      write_placeholder
      parameters << clause.limit
    end

    def visit_clause(clause : Focus::OffsetClause) : Nil
      write "OFFSET "
      write_placeholder
      parameters << clause.offset
    end

    def visit_clause(clause : Focus::GroupByClause) : Nil
      write "GROUP BY "
      visit_list clause.group_bys
    end

    def visit_clause(clause : Focus::HavingClause) : Nil
      write "HAVING "
      render_unwrapped(clause.expression)
    end

    def visit_clause(clause : Focus::InsertClause) : Nil
      write "INSERT INTO "
      clause.table.accept(self)
      wrap_in_parens { visit_list(clause.columns) }
    end

    def visit_clause(clause : Focus::ValuesClause) : Nil
      write "VALUES "
      visit_list clause.rows
    end

    def visit_clause(clause : Focus::ValuesClause::Row) : Nil
      wrap_in_parens { visit_list(clause.values) }
    end

    def visit_clause(clause : Focus::OnConflictClause) : Nil
      write "ON CONFLICT "
      if !clause.columns.empty?
        wrap_in_parens { visit_list(clause.columns) }
      end
      write "#{clause.action} "
    end

    def visit_clause(clause : Focus::QueryClause) : Nil
      clause.query.accept(self)
    end

    def visit_clause(clause : Focus::ReturningClause) : Nil
      write "RETURNING "
      visit_list clause.columns
    end

    def visit_clause(clause : Focus::UpdateClause) : Nil
      write "UPDATE "
      clause.table.accept(self)
    end

    def visit_clause(clause : Focus::SetClause) : Nil
      write "SET "
      visit_list clause.set_columns
    end

    def visit_clause(clause : Focus::SetClause::Column) : Nil
      clause.column.accept(self)
      write "= "
      if clause.value.is_a?(Focus::SelectStatement)
        wrap_in_parens { clause.value.accept(self) }
      else
        clause.value.accept(self)
      end
    end

    def visit_clause(clause : Focus::DeleteClause) : Nil
      write "DELETE FROM "
      clause.table.accept(self)
    end

    def visit_clause(clause : Focus::ForClause) : Nil
      write "FOR "
      case clause.strength
      when .update?        then write "UPDATE "
      when .no_key_update? then write "NO KEY UPDATE "
      when .share?         then write "SHARE "
      when .key_share?     then write "KEY SHARE "
      end

      tables = clause.tables
      if tables && !tables.empty?
        remove_last_blank
        write " OF "
        visit_list tables
      end

      case clause.wait_policy
      when .nil?
        # do nothing
      when .nowait?
        write "NOWAIT "
      when .skip_locked?
        write "SKIP LOCKED "
      end
    end

    def visit_clause(clause : Focus::Clause) : Nil
      raise "shouldn't get here. implement #{clause.class} handling"
    end
  end
end
