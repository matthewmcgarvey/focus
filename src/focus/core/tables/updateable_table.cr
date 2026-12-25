# Data modification operations available on tables.
module Focus::UpdateableTable
  # Starts an INSERT into this table.
  def insert(*columns : Focus::Column) : Focus::InsertStatement
    Focus.insert(self, *columns)
  end

  # Starts an UPDATE of this table.
  def update : Focus::UpdateStatement
    Focus.update(self)
  end

  # Starts a DELETE from this table.
  def delete : Focus::DeleteStatement
    Focus.delete(self)
  end
end
