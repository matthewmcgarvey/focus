# A WITH or WITH RECURSIVE statement.
abstract class Focus::WithStatement < Focus::Statement
  getter ctes : Array(Focus::CommonTableExpression)
  getter primary_statement : Focus::Statement?
  getter? recursive : Bool

  def initialize(@ctes : Array(Focus::CommonTableExpression), @recursive : Bool = false)
  end

  def statement(stmt : Focus::Statement) : self
    @primary_statement = stmt
    self
  end

  def statement_type : Focus::SqlFormatter::StatementType
    Focus::SqlFormatter::StatementType::WITH_STMT_TYPE
  end

  def ordered_clauses : Array(Focus::Clause)
    raise "this shouldn't be called"
  end
end
