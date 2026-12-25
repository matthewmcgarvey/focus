# SQL formatter for SQLite syntax and parameter placeholders.
class Focus::SQLite::Formatter < Focus::SqlFormatter
  def visit_clause(clause : Focus::InsertClause) : Nil
    write "INSERT "
    if algorithm = clause.conflict_algorithm
      case algorithm
      when .ignore?  then write "OR IGNORE "
      when .replace? then write "OR REPLACE "
      end
    end
    write "INTO "
    clause.table.accept(self)
    wrap_in_parens { visit_list(clause.columns) }
  end

  def visit_expression(expression : Focus::FunctionExpression) : Nil
    case expression.name
    when "GREATEST", "LEAST"
      visit_greatest_or_least(expression)
    else
      super
    end
  end

  # SQLite's multi-argument MAX/MIN return NULL if any argument is NULL, unlike
  # PostgreSQL's GREATEST/LEAST. Build a COALESCE candidate per argument so NULLs
  # are ignored, while an all-NULL input still produces NULL.
  private def visit_greatest_or_least(expression : Focus::FunctionExpression) : Nil
    arguments = expression.parameters
    if arguments.size == 1
      arguments.first.accept(self)
      return
    end

    coalesced_arguments = arguments.each_with_index.map do |argument, index|
      coalesce_arguments = [argument] of Focus::Expression
      arguments.each_with_index do |other, other_index|
        coalesce_arguments << other unless other_index == index
      end
      Focus::FunctionExpression.new("COALESCE", coalesce_arguments).as(Focus::Expression)
    end.to_a

    function_name = expression.name == "GREATEST" ? "MAX" : "MIN"
    Focus::FunctionExpression.new(function_name, coalesced_arguments).accept(self)
  end
end
