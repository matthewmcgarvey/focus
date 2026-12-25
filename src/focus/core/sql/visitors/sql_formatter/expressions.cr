# Expressions handled by the shared SQL formatter.
module Focus::SqlFormatting
  module Expressions
    def visit_expression(expression : Focus::AliasedExpression) : Nil
      expression.inner.accept(self)
      write "AS "
      write_identifier(expression.alias)
      write " "
    end

    def visit_expression(expression : Focus::BetweenOperatorExpression) : Nil
      expression.expression.accept(self)
      write "NOT " if expression.negated?
      write "BETWEEN "
      expression.min.accept(self)
      write "AND "
      expression.max.accept(self)
    end

    def visit_expression(expression : Focus::CaseExpression) : Nil
      write "CASE "
      expression.branches.each do |condition, result|
        write "WHEN "
        condition.accept(self)
        write "THEN "
        result.accept(self)
      end
      if else_expression = expression.else_expression
        write "ELSE "
        else_expression.accept(self)
      end
      write "END "
    end

    def visit_expression(expression : Focus::ComplexExpression) : Nil
      write "("
      expression.inner.accept(self)
      remove_last_blank
      write ") "
    end

    # Renders a BoolExpression without outer parentheses (for top-level contexts)
    private def render_unwrapped(expression : Focus::BoolExpression) : Nil
      if inner = expression.inner
        if inner.is_a?(Focus::ComplexExpression)
          # Skip the ComplexExpression's parentheses, render its inner directly
          inner.inner.accept(self)
        else
          inner.accept(self)
        end
      else
        # No inner expression (e.g., BoolColumn), render normally
        expression.accept(self)
      end
    end

    def visit_expression(expression : Focus::WindowExpression) : Nil
      expression.inner.accept(self)
      write "OVER "
      wrap_in_parens { expression.windows.each(&.accept(self)) }
    end

    def visit_expression(expression : Focus::BoolExpression) : Nil
      expression.inner.try(&.accept(self))
    end

    def visit_expression(expression : Focus::BinaryExpression) : Nil
      expression.left.accept(self)
      write "#{expression.operator} "
      expression.right.accept(self)
    end

    def visit_expression(expression : Focus::IntExpression(T)) : Nil forall T
      expression.inner.try(&.accept(self))
    end

    def visit_expression(expression : Focus::FloatExpression(T)) : Nil forall T
      expression.inner.try(&.accept(self))
    end

    def visit_expression(expression : Focus::StringExpression) : Nil
      expression.inner.try(&.accept(self))
    end

    def visit_expression(expression : Focus::DateExpression) : Nil
      expression.inner.try(&.accept(self))
    end

    def visit_expression(expression : Focus::TimestampExpression) : Nil
      expression.inner.try(&.accept(self))
    end

    def visit_expression(expression : Focus::TimestampTzExpression) : Nil
      expression.inner.try(&.accept(self))
    end

    def visit_expression(expression : Focus::TimeExpression) : Nil
      expression.inner.try(&.accept(self))
    end

    def visit_expression(expression : Focus::IntervalExpression) : Nil
      expression.inner.try(&.accept(self))
    end

    def visit_expression(expression : Focus::JsonbExpression) : Nil
      expression.inner.try(&.accept(self))
    end

    def visit_expression(expression : Focus::WildcardExpression) : Nil
      if table_name = expression.table_name
        write_identifier(table_name)
        write "."
      end
      write "* "
    end

    def visit_expression(expression : Focus::AggregateExpression) : Nil
      write expression.type.to_s
      wrap_in_parens do
        write "DISTINCT " if expression.distinct?
        expression.argument.accept(self)
      end
      if filter = expression.filter
        write "FILTER "
        wrap_in_parens do
          write "WHERE "
          render_unwrapped(filter)
        end
      end
    end

    def visit_expression(expression : Focus::FunctionExpression) : Nil
      name = expression.name.presence
      write name if name

      if !expression.no_brackets?
        wrap_in_parens { visit_list(expression.parameters) }
      end
    end

    def visit_expression(expression : Focus::StatementExpression) : Nil
      wrap_in_parens { expression.statement.accept(self) }
    end

    def visit_expression(expression : Focus::CastExpression) : Nil
      write "CAST("
      expression.expression.accept(self)
      write "AS "
      write expression.cast_type
      write ") "
    end

    def visit_expression(expression : Focus::ValueExpression) : Nil
      write_placeholder
      parameters << expression.value
    end

    def visit_expression(expression : Focus::PostfixOperatorExpression)
      expression.expression.accept(self)
      write "#{expression.operator} "
    end

    def visit_expression(expression : Focus::PrefixOperatorExpression)
      write "#{expression.operator} "
      expression.expression.accept(self)
    end

    def visit_expression(expression : Focus::NullLiteral)
      write "NULL "
    end

    def visit_expression(expression : Focus::ColumnReferenceExpression)
      if table_name = expression.table_name
        write_identifier table_name
        write "."
      end
      write_identifier(expression.column_name)
      write " "
    end

    def visit_expression(expression : Focus::Expression) : Nil
      raise "shouldn't get here. implement visit_expression for #{expression.class}"
    end
  end
end
