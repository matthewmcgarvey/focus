require "../sqlite_spec_helper"
require "../../src/focus/generator/common/metadata/*"
require "../../src/focus/generator/common/query_set"
require "../../src/focus/generator/sqlite/query_set"

describe Focus::SQLite::QuerySet do
  it "identifies virtual and stored generated columns" do
    in_transaction do |connection|
      connection.exec(<<-SQL)
        CREATE TABLE focus_generated_columns_spec (
          source INTEGER,
          virtual_value INTEGER GENERATED ALWAYS AS (source * 2) VIRTUAL,
          stored_value INTEGER GENERATED ALWAYS AS (source + 1) STORED
        )
      SQL

      columns = Focus::SQLite::QuerySet.new(connection)
        .get_table_columns_metadata(connection, "focus_generated_columns_spec")

      columns.map { |column| {column.name, column.is_generated?} }.should eq([
        {"source", false},
        {"virtual_value", true},
        {"stored_value", true},
      ])
    end
  end
end
