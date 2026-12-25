# Visitor interface used to render Focus expressions, clauses, and statements.
abstract class Focus::SqlVisitor
  abstract def visit_statement(statement : Focus::Statement) : Nil
  abstract def visit_clause(clause : Focus::Clause) : Nil
  abstract def visit_expression(expression : Focus::Expression) : Nil
  abstract def visit_token(token : Focus::Token) : Nil
end
