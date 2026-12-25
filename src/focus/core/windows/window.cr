# Window partitioning, ordering, and frame settings for a window function.
class Focus::Window
  getter partition_by : Array(Focus::Expression)?
  getter order_by : Focus::OrderByListClause?
  getter frame : Focus::WindowFrame?

  def initialize(
    @partition_by : Array(Focus::Expression)? = nil,
    @order_by : Focus::OrderByListClause? = nil,
    @frame : Focus::WindowFrame? = nil,
  )
  end

  def accept(visitor : Focus::SqlVisitor) : Nil
    visitor.visit_window(self)
  end
end
