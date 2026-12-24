module Focus::PG::Statement
  def dialect : Focus::Dialect
    Focus::PG::Dialect.new
  end

  def explain(
    analyze : Bool? = nil,
    verbose : Bool? = nil,
    costs : Bool? = nil,
    settings : Bool? = nil,
    generic_plan : Bool? = nil,
    buffers : Bool? = nil,
    serialize : Focus::PG::ExplainStatement::Serialize? = nil,
    wal : Bool? = nil,
    timing : Bool? = nil,
    summary : Bool? = nil,
    memory : Bool? = nil,
    io : Bool? = nil,
    format : Focus::PG::ExplainStatement::Format? = nil,
  ) : Focus::PG::ExplainStatement
    Focus::PG::ExplainStatement.new(
      self,
      analyze: analyze,
      verbose: verbose,
      costs: costs,
      settings: settings,
      generic_plan: generic_plan,
      buffers: buffers,
      serialize: serialize,
      wal: wal,
      timing: timing,
      summary: summary,
      memory: memory,
      io: io,
      format: format
    )
  end
end
