# SQLite SQL formatting and statement construction.
class Focus::SQLite::Dialect < Focus::Dialect
  def initialize
    super(name: "SQLite", package_name: "sqlite")
  end

  def formatter : Focus::SqlFormatter
    Focus::SQLite::Formatter.new
  end

  def select(fields : Array(Focus::Expression)) : Focus::SelectStatement
    Focus::SQLite.select(fields)
  end

  def select : Focus::SelectStatement
    Focus::SQLite.select
  end
end
