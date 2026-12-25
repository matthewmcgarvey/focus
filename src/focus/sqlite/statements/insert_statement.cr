class Focus::SQLite::InsertStatement < Focus::InsertStatement
  include Focus::SQLite::Statement

  # Applies SQLite's INSERT OR REPLACE conflict algorithm.
  def or_replace : self
    insert_clause.conflict_algorithm = Focus::InsertClause::ConflictAlgorithm::REPLACE
    self
  end

  # Applies SQLite's INSERT OR IGNORE conflict algorithm.
  def or_ignore : self
    insert_clause.conflict_algorithm = Focus::InsertClause::ConflictAlgorithm::IGNORE
    self
  end
end
