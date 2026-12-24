require "../pg_spec_helper"

describe "PG EXPLAIN" do
  it "formats PostgreSQL EXPLAIN options and preserves bound parameters" do
    query = Employees.select(Employees.id)
      .where(Employees.id.eq(Focus::PG.int32(1)))
    explain = query.explain(
      analyze: true,
      verbose: false,
      costs: false,
      settings: true,
      generic_plan: true,
      buffers: true,
      serialize: Focus::PG::ExplainStatement::Serialize::TEXT,
      wal: true,
      timing: false,
      summary: false,
      memory: true,
      io: true,
      format: Focus::PG::ExplainStatement::Format::JSON
    )

    sql, args = explain.to_sql_with_args
    sql.should eq("EXPLAIN (ANALYZE, VERBOSE FALSE, COSTS FALSE, SETTINGS, GENERIC_PLAN, BUFFERS, SERIALIZE TEXT, WAL, TIMING FALSE, SUMMARY FALSE, MEMORY, IO, FORMAT JSON) SELECT employees.id FROM employees WHERE employees.id = $1")
    args.should eq([1])

    query.explain.query_all(PG_DATABASE, as: String).should_not be_empty
  end
end
