class Focus::SQLite::ExplainStatement < Focus::ExplainStatement
  include Focus::SQLite::Statement

  enum Mode
    EXPLAIN
    QUERY_PLAN
  end

  getter mode : Mode

  def initialize(statement : Focus::Statement, @mode : Mode = Mode::EXPLAIN)
    super(statement)
  end

  def explain_prefix : String
    case mode
    when Mode::EXPLAIN
      "EXPLAIN"
    when Mode::QUERY_PLAN
      "EXPLAIN QUERY PLAN"
    else
      raise "unreachable EXPLAIN mode"
    end
  end
end
