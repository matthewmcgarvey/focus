# PostgreSQL transaction IDs are integer-like in expressions but are not
# ordinary schema columns or application-model fields.
class Focus::PG::XidColumn < Focus::IntColumn(Int32)
end

class Focus::PG::CidColumn < Focus::IntColumn(Int32)
end

class Focus::PG::OidColumn < Focus::IntColumn(Int32)
end

class Focus::PG::TidColumn < Focus::Expression
  include Focus::Column

  def initialize(@column_name : String, @table_name : String? = nil)
  end

  def eq(rhs : Focus::PG::TidColumn) : Focus::BoolExpression
    comparison("=", rhs)
  end

  def eq(rhs : Focus::StringExpression) : Focus::BoolExpression
    comparison("=", Focus::PG.cast(rhs).as_type("TID"))
  end

  def not_eq(rhs : Focus::PG::TidColumn) : Focus::BoolExpression
    comparison("!=", rhs)
  end

  def not_eq(rhs : Focus::StringExpression) : Focus::BoolExpression
    comparison("!=", Focus::PG.cast(rhs).as_type("TID"))
  end

  private def comparison(operator : String, rhs : Focus::Expression) : Focus::BoolExpression
    expression = Focus::BinaryExpression.new(left: self, right: rhs, operator: operator)
    Focus::BoolExpression.new(Focus::ComplexExpression.new(expression))
  end
end
