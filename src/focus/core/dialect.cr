# SQL generation behavior for a particular database dialect.
abstract class Focus::Dialect
  getter name : String
  getter package_name : String

  def initialize(@name : String, @package_name : String)
  end

  # Returns a formatter configured for this dialect.
  def formatter : Focus::SqlFormatter
    Focus::SqlFormatter.new
  end

  # Creates a SELECT statement projecting the given expressions.
  def select(fields : Array(Focus::Expression)) : Focus::SelectStatement
    raise NotImplementedError.new("#{name} dialect does not implement SELECT construction")
  end

  # Creates a SELECT statement with a wildcard projection.
  def select : Focus::SelectStatement
    self.select([] of Focus::Expression)
  end
end
