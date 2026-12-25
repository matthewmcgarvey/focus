require "../pg_spec_helper"
require "../../src/focus/generator/common/metadata/*"
require "../../src/focus/generator/common/query_set"
require "../../src/focus/generator/pg/query_set"

describe Focus::PG::QuerySet do
  it "includes materialized views only in view metadata" do
    in_transaction do |connection|
      connection.exec("CREATE MATERIALIZED VIEW focus_test_matview AS SELECT 1::integer AS id")

      schema = Focus::PG::QuerySet.new(connection).get_schema("public")

      schema.tables_metadata.count { |table| table.name == "focus_test_matview" }.should eq(0)
      schema.views_metadata.count { |view| view.name == "focus_test_matview" }.should eq(1)
    end
  end
end
