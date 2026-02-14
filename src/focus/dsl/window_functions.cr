module Focus::Dsl::WindowFunctions
  def partition_by(*exprs : Focus::Expression) : Focus::Window
    Focus::Window.new(partition_by: exprs.to_a(&.as(Focus::Expression)))
  end

  def order_by(*order_bys : Focus::OrderByClause) : Focus::Window
    order_by_list = Focus::OrderByListClause.new(order_bys.to_a)
    Focus::Window.new(order_by: order_by_list)
  end
end
