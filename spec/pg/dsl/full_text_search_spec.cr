require "../../spec_helper"
require "../../../src/focus/pg"

describe "Focus::PG full-text search" do
  it "builds a tsvector document and plainto_tsquery match" do
    table = Focus::PG::Table.new(
      nil,
      "videos",
      nil,
      [
        Focus::StringColumn.new("title", "videos"),
        Focus::StringColumn.new("author", "videos"),
      ].select(Focus::Expression)
    )
    document = Focus::PG.to_tsvector(table.columns[0].as(Focus::StringColumn))
      .concat(Focus::PG.to_tsvector(table.columns[1].as(Focus::StringColumn)))
    query = Focus::PG.plainto_tsquery(Focus::PG.string("music and live"))

    statement = table.select.where(document.matches(query))
    sql, args = statement.to_sql_with_args

    sql.should eq(
      "SELECT * FROM videos WHERE to_tsvector(videos.title) || to_tsvector(videos.author) @@ plainto_tsquery($1)"
    )
    args.should eq(["music and live"] of DB::Any)
  end

  it "supports explicit text-search configurations and query parsers" do
    title = Focus::StringColumn.new("title", "videos")
    config = Focus::PG.string("english")
    statement = Focus::PG.select(
      Focus::PG.to_tsvector(config, title),
      Focus::PG.plainto_tsquery(config, Focus::PG.string("music and live")),
      Focus::PG.phraseto_tsquery(Focus::PG.string("music live")),
      Focus::PG.websearch_to_tsquery(config, Focus::PG.string("\"music live\" -remix")),
      Focus::PG.to_tsquery(Focus::PG.string("music & live"))
    )

    sql, args = statement.to_sql_with_args
    sql.should eq(
      "SELECT to_tsvector(CAST($1 AS REGCONFIG), videos.title), plainto_tsquery(CAST($2 AS REGCONFIG), $3), " \
      "phraseto_tsquery($4), websearch_to_tsquery(CAST($5 AS REGCONFIG), $6), to_tsquery($7)"
    )
    args.should eq(["english", "english", "music and live", "music live", "english", "\"music live\" -remix", "music & live"] of DB::Any)
  end

  it "ranks vectors and creates headlines" do
    title = Focus::StringColumn.new("title", "videos")
    vector = Focus::PG.to_tsvector(title).setweight(Focus::PG.string("A"))
    query = Focus::PG.websearch_to_tsquery(Focus::PG.string("music"))
    weights = Focus::PG.float32_array([0.1_f32, 0.2_f32, 0.4_f32, 1.0_f32])
    rank = Focus::PG.ts_rank(weights, vector, query, Focus::PG.int32(2))
    cover_rank = Focus::PG.ts_rank_cd(vector, query)
    headline = Focus::PG.ts_headline(
      Focus::PG.string("english"),
      title,
      query,
      Focus::PG.string("StartSel=<b>, StopSel=</b>")
    )
    statement = Focus::PG.select(rank, cover_rank, headline)

    sql, args = statement.to_sql_with_args
    sql.should eq(
      "SELECT ts_rank(CAST(ARRAY[$1, $2, $3, $4] AS REAL[]), " \
      "setweight(to_tsvector(videos.title), CAST($5 AS \"char\")), websearch_to_tsquery($6), $7), " \
      "ts_rank_cd(setweight(to_tsvector(videos.title), CAST($8 AS \"char\")), websearch_to_tsquery($9)), " \
      "ts_headline(CAST($10 AS REGCONFIG), videos.title, websearch_to_tsquery($11), $12)"
    )
    args.should eq(
      [0.1_f32, 0.2_f32, 0.4_f32, 1.0_f32, "A", "music", 2, "A", "music", "english", "music", "StartSel=<b>, StopSel=</b>"] of DB::Any
    )
  end

  it "composes tsquery expressions and supports match in either operand order" do
    query = Focus::PG.plainto_tsquery(Focus::PG.string("music"))
    phrase = Focus::PG.phraseto_tsquery(Focus::PG.string("live concert"))
    combined = query.conjunction(phrase).disjunction(query.negate).followed_by(phrase)
    vector = Focus::PG.to_tsvector(Focus::PG.string("music live concert"))

    statement = Focus::PG.select(combined.matches(vector), vector.matches(query))
    sql, args = statement.to_sql_with_args
    sql.should eq(
      "SELECT to_tsvector($1) @@ (((plainto_tsquery($2) && phraseto_tsquery($3)) || !! (plainto_tsquery($4))) <-> " \
      "phraseto_tsquery($5)), to_tsvector($6) @@ plainto_tsquery($7)"
    )
    args.should eq(["music live concert", "music", "live concert", "music", "live concert", "music live concert", "music"] of DB::Any)
  end
end
