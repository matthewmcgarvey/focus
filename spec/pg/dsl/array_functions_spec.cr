require "../../spec_helper"
require "../../../src/focus/pg"

describe "Focus::PG array functions" do
  it "builds array_remove and cardinality expressions" do
    array = Focus::PG.string_array(["a", "b"])
    removed = Focus::PG.array_remove(array, Focus::PG.string("a"))
    query = Focus::PG.select(Focus::PG.cardinality(removed))

    sql, args = query.to_sql_with_args
    sql.should eq("SELECT CARDINALITY(ARRAY_REMOVE(CAST(ARRAY[$1, $2] AS TEXT[]), $3))")
    args.should eq(["a", "b", "a"] of DB::Any)
  end

  it "builds ANY as a typed scalar expression" do
    table = Focus::PG::Table.new(
      nil,
      "users",
      nil,
      [Focus::ArrayColumn(Focus::StringExpression).new("subscriptions", "users")].select(Focus::Expression)
    )
    subscriptions = Focus::ArrayColumn(Focus::StringExpression).new("subscriptions", "users")
    email = Focus::StringColumn.new("email", "users")
    query = table.select.where(email.eq(Focus::PG.any(subscriptions)))

    query.to_sql.should eq("SELECT * FROM users WHERE users.email = ANY(users.subscriptions)")
  end

  it "builds array_position and unnest expressions" do
    array = Focus::PG.int64_array([3_i64, 5_i64])
    index = Focus::IntColumn(Int64).new("index", "playlist_videos")
    position = Focus::PG.array_position(array, index)
    unnest = Focus::PG.unnest(Focus::PG.string_array(["channel"])).aliased("channel")

    Focus::PG.select(position).to_sql.should eq("SELECT ARRAY_POSITION(CAST(ARRAY[$1, $2] AS BIGINT[]), playlist_videos.index)")
    Focus::PG.select(unnest).to_sql.should eq("SELECT UNNEST(CAST(ARRAY[$1] AS TEXT[])) AS channel")
  end
end
