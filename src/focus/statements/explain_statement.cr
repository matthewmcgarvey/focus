abstract class Focus::ExplainStatement < Focus::Statement
  getter statement : Focus::Statement

  def initialize(@statement : Focus::Statement)
  end

  abstract def explain_prefix : String

  def accept(visitor : Focus::SqlVisitor) : Nil
    visitor.visit_statement(self)
  end

  def statement_type : Focus::SqlFormatter::StatementType
    Focus::SqlFormatter::StatementType::EXPLAIN_STMT_TYPE
  end

  def ordered_clauses : Array(Focus::Clause)
    [] of Focus::Clause
  end
end
