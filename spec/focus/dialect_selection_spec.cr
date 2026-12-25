require "../spec_helper"
require "../../src/focus/pg"
require "../../src/focus/sqlite"

describe "Focus dialect-aware relation selection" do
  it "keeps PG dialect for aliased subqueries and joins when SQLite is loaded too" do
    email = Focus::StringColumn.new("email", "users")
    users = Focus::PG::Table.new(nil, "users", nil, [email].select(Focus::Expression))
    subquery = users.select(email)
      .where(email.eq(Focus::PG.string("person@example.test")))
      .aliased("u")

    subquery_email = Focus::StringColumn.new("email", "u")
    query = subquery.select(subquery_email)
      .where(subquery_email.eq(Focus::PG.string("person@example.test")))

    query.to_sql_with_args.should eq(
      {
        "SELECT u.email FROM (SELECT users.email FROM users WHERE users.email = $1) u WHERE u.email = $2",
        ["person@example.test", "person@example.test"] of DB::Any,
      }
    )
    users.lock.in_access_share.to_sql.should eq("LOCK TABLE users IN ACCESS SHARE MODE")

    roles = Focus::PG::Table.new(nil, "roles", nil, [] of Focus::Expression)
    join = users.inner_join(roles)
    join_query = join.select(email).where(email.eq(Focus::PG.string("person@example.test")))
    join_query.to_sql_with_args.should eq(
      {
        "SELECT users.email FROM users INNER JOIN roles WHERE users.email = $1",
        ["person@example.test"] of DB::Any,
      }
    )
  end

  it "keeps SQLite dialect for aliased subqueries and joins when PG is loaded too" do
    email = Focus::StringColumn.new("email", "users")
    users = Focus::SQLite::Table.new(nil, "users", nil, [email].select(Focus::Expression))
    subquery = users.select(email)
      .where(email.eq(Focus::SQLite.string("person@example.test")))
      .aliased("u")

    subquery_email = Focus::StringColumn.new("email", "u")
    query = subquery.select(subquery_email)
      .where(subquery_email.eq(Focus::SQLite.string("person@example.test")))

    query.to_sql_with_args.should eq(
      {
        "SELECT u.email FROM (SELECT users.email FROM users WHERE users.email = ?) u WHERE u.email = ?",
        ["person@example.test", "person@example.test"] of DB::Any,
      }
    )

    roles = Focus::SQLite::Table.new(nil, "roles", nil, [] of Focus::Expression)
    join = users.inner_join(roles)
    join_query = join.select(email).where(email.eq(Focus::SQLite.string("person@example.test")))
    join_query.to_sql_with_args.should eq(
      {
        "SELECT users.email FROM users INNER JOIN roles WHERE users.email = ?",
        ["person@example.test"] of DB::Any,
      }
    )
  end

  it "gives table functions the dialect of the module that constructs them" do
    pg_rows = Focus::PG.table_function("generate_series", Focus::PG.int32(1), Focus::PG.int32(3))
    pg_sql, pg_args = pg_rows.select.to_sql_with_args
    pg_sql.should eq("SELECT * FROM generate_series($1, $2)")
    pg_args.should eq([1, 3] of DB::Any)

    sqlite_rows = Focus::SQLite.table_function("json_each", Focus::SQLite.string("[1,2,3]"))
    sqlite_sql, sqlite_args = sqlite_rows.select.to_sql_with_args
    sqlite_sql.should eq("SELECT * FROM json_each(?)")
    sqlite_args.should eq(["[1,2,3]"] of DB::Any)
  end
end
