# SQL formatter for PostgreSQL syntax and parameter placeholders.
class Focus::PG::Formatter < Focus::SqlFormatter
  property argument_counter = 1

  def visit_statement(statement : Focus::PG::LockStatement) : Nil
    write "LOCK TABLE "
    statement.table.accept(self)
    write "IN "
    write "#{statement.lock_mode.to_s.gsub('_', ' ')} "
    write "MODE "
    write "NOWAIT" if statement.no_wait?
  end

  def visit_expression(expression : Focus::ArrayExpression(T)) : Nil forall T
    expression.inner.try(&.accept(self))
  end

  def visit_expression(expression : Focus::PG::ArrayAccessExpression) : Nil
    wrap_in_parens { expression.array.accept(self) }
    remove_last_blank
    write "["
    expression.index.accept(self)
    remove_last_blank
    write "] "
  end

  def visit_literal(literal : Focus::ArrayLiteral(T)) : Nil forall T
    write "ARRAY["
    visit_list literal.value
    remove_last_blank
    write "] "
  end

  protected def write_placeholder
    write "$#{argument_counter} "
    self.argument_counter += 1
  end
end
