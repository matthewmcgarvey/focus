require "../../spec_helper"
require "../../../src/focus/pg"
require "../../../src/focus/generator/common/metadata/*"
require "../../../src/focus/generator/common/column_type_mapping"
require "../../../src/focus/generator/common/templates/table_template"
require "../../../src/focus/generator/common/query_set"
require "../../../src/focus/generator/common/template"
require "../../../src/focus/generator/common/compatibility"

describe Focus::Generator::Templates::TableTemplate do
  it "uses custom type mappings for scalar and array columns" do
    table = Focus::Generator::Metadata::Table.new("places")
    table.columns = [
      metadata_column("location", "geometry"),
      metadata_column("locations", "geometry", dimensions: 1),
    ]
    mapping = Focus::Generator::ColumnTypeMapping.new(
      sql_type: "geometry",
      column_type: "Focus::PG::PostGIS::GeometryColumn",
      array_element_type: "Focus::PG::PostGIS::GeometryExpression"
    )
    template = Focus::Generator::Templates::TableTemplate.new(
      "Gen::Test",
      "Tables",
      "public",
      Focus::PG::Dialect.new,
      table,
      [mapping]
    )
    io = IO::Memory.new
    template.to_s(io)
    generated = io.to_s

    generated.should contain("getter location : Focus::PG::PostGIS::GeometryColumn")
    generated.should contain("getter locations : Focus::ArrayColumn(Focus::PG::PostGIS::GeometryExpression)")
    generated.should contain("@location = Focus::PG::PostGIS::GeometryColumn.new(\"location\", table_name)")
  end

  it "keeps built-in mappings fully qualified" do
    table = Focus::Generator::Metadata::Table.new("places")
    table.columns = [metadata_column("name", "text")]
    template = Focus::Generator::Templates::TableTemplate.new(
      "Gen::Test",
      "Tables",
      "public",
      Focus::PG::Dialect.new,
      table
    )
    io = IO::Memory.new
    template.to_s(io)

    io.to_s.should contain("getter name : Focus::StringColumn")
  end

  it "retains compatibility aliases for generator types" do
    table = Focus::Metadata::Table.new("legacy_places")
    table.should be_a(Focus::Generator::Metadata::Table)
    Focus::QuerySet::TableType::BaseTable.should eq(Focus::Generator::QuerySet::TableType::BaseTable)
    Focus::Templates::TableTemplate.should eq(Focus::Generator::Templates::TableTemplate)
    Focus::Template.should eq(Focus::Generator::Template)
  end
end

private def metadata_column(name : String, type_name : String, dimensions : Int32 = 0) : Focus::Generator::Metadata::Column
  data_type = Focus::Generator::Metadata::Column::DataType.new(type_name, "base", false, dimensions)
  Focus::Generator::Metadata::Column.new(name, false, false, false, false, data_type)
end
