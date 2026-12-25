# A joined pair of readable relations.
class Focus::JoinTable
  include Focus::ReadableTable
  include Focus::SerializableTable

  enum JoinType
    INNER
    LEFT
    RIGHT
    FULL
    CROSS
  end

  getter lhs : Focus::ReadableTable
  getter rhs : Focus::ReadableTable
  getter join_type : JoinType
  getter condition : BoolExpression?
  getter using_columns : Array(Focus::ColumnToken)?

  def initialize(@lhs, @rhs, @join_type, @condition, @using_columns = nil)
    raise ArgumentError.new("a join cannot have both ON and USING") if condition && using_columns
    raise ArgumentError.new("USING requires at least one column") if using_columns.try(&.empty?)
    raise ArgumentError.new("CROSS JOIN cannot have an ON condition") if join_type.cross? && condition
  end

  def dialect : Focus::Dialect
    lhs.dialect
  end
end
