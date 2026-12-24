class Focus::SelectTable
  include Focus::ReadableTable
  include Focus::SerializableTable

  getter statement : Focus::Statement
  getter alias : String
  getter column_aliases : Array(Focus::ColumnReferenceExpression)?

  def initialize(@statement : Focus::Statement, @alias : String, @column_aliases : Array(Focus::ColumnReferenceExpression)? = nil)
  end
end
