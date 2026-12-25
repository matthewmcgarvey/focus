class Focus::LateralTable < Focus::SelectTable
  def accept(visitor : Focus::SqlVisitor) : Nil
    visitor.visit_table(self)
  end
end
