# A table-valued SQL function usable as a FROM relation.
class Focus::TableFunction
  include Focus::ReadableTable
  include Focus::SerializableTable

  getter name : String
  getter arguments : Array(Focus::Expression)
  getter dialect : Focus::Dialect
  getter table_alias : String?

  def initialize(
    @name : String,
    @arguments : Array(Focus::Expression),
    @dialect : Focus::Dialect,
    @table_alias : String? = nil,
  )
    raise ArgumentError.new("table function name cannot be empty") if name.empty?
    raise ArgumentError.new("table function name has an empty identifier") if name.split('.').any?(&.empty?)
    raise ArgumentError.new("table function alias cannot be empty") if table_alias.try(&.empty?)
  end

  def aliased(table_alias : String) : self
    Focus::TableFunction.new(name, arguments, dialect, table_alias)
  end
end
