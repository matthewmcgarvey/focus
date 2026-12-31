require "spec"
require "cling"
require "../../src/focus"
require "../../src/focus/generator/common"
require "../../src/focus/cli/run_command"

describe Focus::CLI::RunCommand do
  it "describes both supported sources for the combined CLI" do
    command = Focus::CLI::RunCommand.new do |_source, _db_url, _output_dir, _schema, _mappings|
    end

    command.options["source"].description.should eq("postgres, sqlite")
  end

  it "does not expose a source option for a specialized CLI" do
    command = Focus::CLI::RunCommand.new("postgres") do |_source, _db_url, _output_dir, _schema, _mappings|
    end

    command.options.has_key?("source").should be_false
  end

  it "passes parsed options to its fixed-dialect generation callback" do
    received_arguments : Array(String)? = nil
    command = Focus::CLI::RunCommand.new("postgres") do |source, db_url, output_dir, schema, mappings|
      received_arguments = [source, db_url, output_dir, schema, mappings.size.to_s]
    end

    command.execute(["--db", "postgres://example/db", "--output", "./generated", "--schema", "custom"], terminate: false).should eq(0)
    received_arguments.should eq(["postgres", "postgres://example/db", "./generated", "custom", "0"])
  end

  it "preserves source selection for the combined CLI" do
    received_source : String? = nil
    command = Focus::CLI::RunCommand.new do |source, _db_url, _output_dir, _schema, _mappings|
      received_source = source
    end

    command.execute(["--source", "sqlite", "--db", "sqlite3://example.db"], terminate: false).should eq(0)
    received_source.should eq("sqlite")
  end

  it "rejects the source option for a specialized CLI" do
    generated = false
    command = Focus::CLI::RunCommand.new("postgres") do |_source, _db_url, _output_dir, _schema, _mappings|
      generated = true
    end
    command.stderr = IO::Memory.new

    expect_raises(Cling::ExecutionError) do
      command.execute(["--source", "sqlite", "--db", "sqlite3://example.db"], terminate: false)
    end
    generated.should be_false
  end
end
