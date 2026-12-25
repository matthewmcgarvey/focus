abstract class Focus::Dialect
  getter name : String
  getter package_name : String

  def initialize(@name : String, @package_name : String)
  end

  def formatter : Focus::SqlFormatter
    Focus::SqlFormatter.new
  end

  def select(fields : Array(Focus::Expression)) : Focus::SelectStatement
    raise NotImplementedError.new("#{name} dialect does not implement SELECT construction")
  end

  def select : Focus::SelectStatement
    self.select([] of Focus::Expression)
  end
end
