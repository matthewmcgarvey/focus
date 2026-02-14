class Focus::Window
  getter partition_by : Array(Focus::Expression)?
  getter order_by : Focus::OrderByListClause?

  def initialize(@partition_by : Array(Focus::Expression)? = nil, @order_by : Focus::OrderByListClause? = nil)
  end

  def accept(visitor : Focus::SqlVisitor) : Nil
    visitor.visit_window(self)
  end
end
