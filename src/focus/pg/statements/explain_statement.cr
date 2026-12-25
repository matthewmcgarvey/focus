class Focus::PG::ExplainStatement < Focus::ExplainStatement
  include Focus::PG::Statement

  enum Format
    TEXT
    XML
    JSON
    YAML
  end

  enum Serialize
    NONE
    TEXT
    BINARY
  end

  getter analyze : Bool?
  getter verbose : Bool?
  getter costs : Bool?
  getter settings : Bool?
  getter generic_plan : Bool?
  getter buffers : Bool?
  getter serialize : Serialize?
  getter wal : Bool?
  getter timing : Bool?
  getter summary : Bool?
  getter memory : Bool?
  getter io : Bool?
  getter format : Format?

  def initialize(
    statement : Focus::Statement,
    @analyze : Bool? = nil,
    @verbose : Bool? = nil,
    @costs : Bool? = nil,
    @settings : Bool? = nil,
    @generic_plan : Bool? = nil,
    @buffers : Bool? = nil,
    @serialize : Serialize? = nil,
    @wal : Bool? = nil,
    @timing : Bool? = nil,
    @summary : Bool? = nil,
    @memory : Bool? = nil,
    @io : Bool? = nil,
    @format : Format? = nil,
  )
    super(statement)
  end

  def explain_prefix : String
    options = [] of String
    append_option(options, "ANALYZE", analyze)
    append_option(options, "VERBOSE", verbose)
    append_option(options, "COSTS", costs)
    append_option(options, "SETTINGS", settings)
    append_option(options, "GENERIC_PLAN", generic_plan)
    append_option(options, "BUFFERS", buffers)
    options << "SERIALIZE #{serialize}" if serialize
    append_option(options, "WAL", wal)
    append_option(options, "TIMING", timing)
    append_option(options, "SUMMARY", summary)
    append_option(options, "MEMORY", memory)
    append_option(options, "IO", io)
    options << "FORMAT #{format}" if format

    return "EXPLAIN" if options.empty?

    "EXPLAIN (#{options.join(", ")})"
  end

  private def append_option(options : Array(String), name : String, value : Bool?) : Nil
    return if value.nil?

    options << (value ? name : "#{name} FALSE")
  end
end
