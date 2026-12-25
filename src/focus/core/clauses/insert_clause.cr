class Focus::InsertClause < Focus::Clause
  enum ConflictAlgorithm
    IGNORE
    REPLACE
  end

  getter table : Focus::ReadableTable
  getter columns : Array(Focus::ColumnToken)
  property conflict_algorithm : ConflictAlgorithm? = nil

  def initialize(@table : Focus::ReadableTable, @columns : Array(Focus::ColumnToken))
  end
end
