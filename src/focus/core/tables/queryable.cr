# Database execution methods shared by query statements.
module Focus::Queryable
  abstract def to_sql_with_args : Tuple(String, Array(DB::Any))

  # Executes a statement that does not return rows.
  def exec(database : Focus::DBConn) : DB::ExecResult
    sql, args = to_sql_with_args
    database.exec(sql, args: args)
  end

  # Executes a query and returns its result set.
  def query(database : Focus::DBConn) : DB::ResultSet
    sql, args = to_sql_with_args
    database.query(sql, args: args)
  end

  # Returns all rows mapped to the requested tuple, named tuple, or class.
  def query_all(database : Focus::DBConn, as types : Tuple)
    sql, args = to_sql_with_args
    database.query_all(sql, args: args, as: types)
  end

  # Returns all rows mapped to the requested shape.
  def query_all(database : Focus::DBConn, as types : NamedTuple)
    sql, args = to_sql_with_args
    database.query_all(sql, args: args, as: types)
  end

  # Returns all rows mapped to instances of the requested class.
  def query_all(database : Focus::DBConn, as types : Class)
    sql, args = to_sql_with_args
    database.query_all(sql, args: args, as: types)
  end

  # Returns one row mapped to the requested tuple.
  def query_one(database : Focus::DBConn, as types : Tuple)
    sql, args = to_sql_with_args
    database.query_one(sql, args: args, as: types)
  end

  # Returns one row mapped to the requested named tuple.
  def query_one(database : Focus::DBConn, as type : NamedTuple)
    sql, args = to_sql_with_args
    database.query_one(sql, args: args, as: type)
  end

  # Returns one row mapped to an instance of `T`.
  def query_one(database : Focus::DBConn, as : T.class) : T forall T
    sql, args = to_sql_with_args
    database.query_one(sql, args: args, as: T)
  end

  # Returns one row if present, or `nil`, mapped to the requested tuple.
  def query_one?(database : Focus::DBConn, as type : Tuple)
    sql, args = to_sql_with_args
    database.query_one?(sql, args: args, as: type)
  end

  # Returns one row if present, or `nil`, mapped to the requested named tuple.
  def query_one?(database : Focus::DBConn, as type : NamedTuple)
    sql, args = to_sql_with_args
    database.query_one?(sql, args: args, as: type)
  end

  # Returns one row if present, or `nil`, mapped to an instance of `T`.
  def query_one?(database : Focus::DBConn, as : T.class) : T? forall T
    sql, args = to_sql_with_args
    database.query_one?(sql, args: args, as: T)
  end
end
