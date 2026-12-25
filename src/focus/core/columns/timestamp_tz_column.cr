# A timestamp table column with a time zone.
class Focus::TimestampTzColumn < Focus::TimestampTzExpression
  include Focus::Column

  def initialize(@column_name : String, @table_name : String? = nil)
  end
end
