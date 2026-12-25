# A timestamp table column without a time zone.
class Focus::TimestampColumn < Focus::TimestampExpression
  include Focus::Column

  def initialize(@column_name : String, @table_name : String? = nil)
  end
end
