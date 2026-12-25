require "../sqlite_spec_helper"

describe "SQLite JSON functions" do
  it "extracts JSON scalars with bound paths and supports comparisons" do
    json = Focus::SQLite.string(%({"score":7}))
    score = Focus::SQLite.json_extract(json, "$.score")

    visitor = Focus::SQLite::Formatter.new
    score.accept(visitor)
    visitor.to_sql.should eq("json_extract(?, ?)")
    visitor.parameters.should eq([%({"score":7}), "$.score"])

    query = Focus::SQLite.select(Focus::SQLite.int32(1))
      .where(score.eq(Focus::SQLite.int32(7)))
    query.query_one(SQLITE_DATABASE, Int32).should eq(1)
  end

  it "constructs JSON arrays and objects" do
    json = Focus::SQLite.json_object(
      Focus::SQLite.string("name"),
      Focus::SQLite.string("Ada"),
      Focus::SQLite.string("scores"),
      Focus::SQLite.json_array(Focus::SQLite.int32(4), Focus::SQLite.int32(5))
    )

    Focus::SQLite.select(json).query_one(SQLITE_DATABASE, String)
      .should eq(%({"name":"Ada","scores":[4,5]}))

    Focus::SQLite.select(Focus::SQLite.json_array).query_one(SQLITE_DATABASE, String)
      .should eq("[]")
    Focus::SQLite.select(Focus::SQLite.json_object).query_one(SQLITE_DATABASE, String)
      .should eq("{}")
  end

  it "aggregates JSON values and key/value pairs" do
    Focus::SQLite.select(Focus::SQLite.json_group_array(Focus::SQLite.int32(4)))
      .query_one(SQLITE_DATABASE, String).should eq("[4]")
    Focus::SQLite.select(
      Focus::SQLite.json_group_object(Focus::SQLite.string("score"), Focus::SQLite.int32(4))
    ).query_one(SQLITE_DATABASE, String).should eq(%({"score":4}))
  end

  it "reports JSON validity, type, and array length" do
    document = Focus::SQLite.string(%({"scores":[4,5]}))

    Focus::SQLite.select(Focus::SQLite.json_valid(document))
      .query_one(SQLITE_DATABASE, Int64).should eq(1)
    Focus::SQLite.select(Focus::SQLite.json_type(document, "$.scores"))
      .query_one(SQLITE_DATABASE, String).should eq("array")
    Focus::SQLite.select(Focus::SQLite.json_array_length(document, "$.scores"))
      .query_one(SQLITE_DATABASE, Int64).should eq(2)
  end

  it "updates and removes JSON paths" do
    document = Focus::SQLite.string(%({"score":7,"active":true}))
    updated = Focus::SQLite.json_set(
      document,
      Focus::SQLite.string("$.score"),
      Focus::SQLite.int32(8)
    )
    removed = Focus::SQLite.json_remove(updated, Focus::SQLite.string("$.active"))

    Focus::SQLite.select(removed).query_one(SQLITE_DATABASE, String)
      .should eq(%({"score":8}))
  end

  it "normalizes, inserts, replaces, quotes, and patches JSON" do
    document = Focus::SQLite.string(%( { "score" : 7 } ))

    Focus::SQLite.select(Focus::SQLite.json(document)).query_one(SQLITE_DATABASE, String)
      .should eq(%({"score":7}))
    Focus::SQLite.select(Focus::SQLite.json_insert(
      document,
      Focus::SQLite.string("$.name"),
      Focus::SQLite.string("Ada")
    )).query_one(SQLITE_DATABASE, String).should eq(%({"score":7,"name":"Ada"}))
    Focus::SQLite.select(Focus::SQLite.json_replace(
      document,
      Focus::SQLite.string("$.score"),
      Focus::SQLite.int32(8)
    )).query_one(SQLITE_DATABASE, String).should eq(%({"score":8}))
    Focus::SQLite.select(Focus::SQLite.json_quote(Focus::SQLite.string("Ada")))
      .query_one(SQLITE_DATABASE, String).should eq(%("Ada"))
    Focus::SQLite.select(Focus::SQLite.json_patch(
      document,
      Focus::SQLite.string(%({"score":9}))
    )).query_one(SQLITE_DATABASE, String).should eq(%({"score":9}))
  end

  it "rejects malformed key/value and path/value argument lists" do
    expect_raises(ArgumentError) do
      Focus::SQLite.json_object(Focus::SQLite.string("name"))
    end

    expect_raises(ArgumentError) do
      Focus::SQLite.json_set(
        Focus::SQLite.string("{}"),
        Focus::SQLite.string("$.name")
      )
    end
  end
end
