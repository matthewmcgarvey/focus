# PostgreSQL SQL formatting and statement construction.
class Focus::PG::Dialect < Focus::Dialect
  def initialize
    super(name: "PG", package_name: "pg")
  end

  def formatter : Focus::SqlFormatter
    Focus::PG::Formatter.new
  end

  def select(fields : Array(Focus::Expression)) : Focus::SelectStatement
    Focus::PG.select(fields)
  end

  def select : Focus::SelectStatement
    Focus::PG.select
  end
end
