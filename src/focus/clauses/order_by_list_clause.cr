class Focus::OrderByListClause < Focus::Clause
  getter order_bys : Array(Focus::OrderByClause)

  def initialize(@order_bys = [] of Focus::OrderByClause)
  end
end
