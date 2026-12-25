# A SELECT statement exposed as a relation under an alias.
class Focus::SelectTable
  include Focus::ReadableTable
  include Focus::SerializableTable

  getter statement : Focus::SelectStatement | Focus::SetStatement
  getter alias : String

  def initialize(@statement : Focus::SelectStatement | Focus::SetStatement, @alias : String)
  end

  def dialect : Focus::Dialect
    statement.dialect
  end
end
