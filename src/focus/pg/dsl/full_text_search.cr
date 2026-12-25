# PostgreSQL full-text search constructors and operators.
module Focus::PG::Dsl::FullTextSearch
  def to_tsvector(document : Focus::StringExpression) : Focus::PG::TsvectorExpression
    expression = Focus::FunctionExpression.new("to_tsvector", [document] of Focus::Expression)
    Focus::PG::TsvectorExpression.new(expression)
  end

  def to_tsvector(config : Focus::StringExpression, document : Focus::StringExpression) : Focus::PG::TsvectorExpression
    expression = Focus::FunctionExpression.new(
      "to_tsvector",
      [regconfig(config), document] of Focus::Expression
    )
    Focus::PG::TsvectorExpression.new(expression)
  end

  def plainto_tsquery(query : Focus::StringExpression) : Focus::PG::TsqueryExpression
    tsquery_function("plainto_tsquery", query)
  end

  def plainto_tsquery(config : Focus::StringExpression, query : Focus::StringExpression) : Focus::PG::TsqueryExpression
    tsquery_function("plainto_tsquery", regconfig(config), query)
  end

  def phraseto_tsquery(query : Focus::StringExpression) : Focus::PG::TsqueryExpression
    tsquery_function("phraseto_tsquery", query)
  end

  def phraseto_tsquery(config : Focus::StringExpression, query : Focus::StringExpression) : Focus::PG::TsqueryExpression
    tsquery_function("phraseto_tsquery", regconfig(config), query)
  end

  def websearch_to_tsquery(query : Focus::StringExpression) : Focus::PG::TsqueryExpression
    tsquery_function("websearch_to_tsquery", query)
  end

  def websearch_to_tsquery(config : Focus::StringExpression, query : Focus::StringExpression) : Focus::PG::TsqueryExpression
    tsquery_function("websearch_to_tsquery", regconfig(config), query)
  end

  def to_tsquery(query : Focus::StringExpression) : Focus::PG::TsqueryExpression
    tsquery_function("to_tsquery", query)
  end

  def to_tsquery(config : Focus::StringExpression, query : Focus::StringExpression) : Focus::PG::TsqueryExpression
    tsquery_function("to_tsquery", regconfig(config), query)
  end

  def ts_rank(
    vector : Focus::PG::TsvectorExpression,
    query : Focus::PG::TsqueryExpression,
    normalization : Focus::IntExpression(Int32)? = nil,
  ) : Focus::FloatExpression(Float32)
    arguments = [vector.as(Focus::Expression), query.as(Focus::Expression)]
    arguments << normalization if normalization
    rank_function("ts_rank", arguments)
  end

  def ts_rank(
    weights : Focus::ArrayExpression(Focus::FloatExpression(Float32)),
    vector : Focus::PG::TsvectorExpression,
    query : Focus::PG::TsqueryExpression,
    normalization : Focus::IntExpression(Int32)? = nil,
  ) : Focus::FloatExpression(Float32)
    arguments = [weights.as(Focus::Expression), vector.as(Focus::Expression), query.as(Focus::Expression)]
    arguments << normalization if normalization
    rank_function("ts_rank", arguments)
  end

  def ts_rank_cd(
    vector : Focus::PG::TsvectorExpression,
    query : Focus::PG::TsqueryExpression,
    normalization : Focus::IntExpression(Int32)? = nil,
  ) : Focus::FloatExpression(Float32)
    arguments = [vector.as(Focus::Expression), query.as(Focus::Expression)]
    arguments << normalization if normalization
    rank_function("ts_rank_cd", arguments)
  end

  def ts_rank_cd(
    weights : Focus::ArrayExpression(Focus::FloatExpression(Float32)),
    vector : Focus::PG::TsvectorExpression,
    query : Focus::PG::TsqueryExpression,
    normalization : Focus::IntExpression(Int32)? = nil,
  ) : Focus::FloatExpression(Float32)
    arguments = [weights.as(Focus::Expression), vector.as(Focus::Expression), query.as(Focus::Expression)]
    arguments << normalization if normalization
    rank_function("ts_rank_cd", arguments)
  end

  def ts_headline(
    document : Focus::StringExpression,
    query : Focus::PG::TsqueryExpression,
    options : Focus::StringExpression? = nil,
  ) : Focus::StringExpression
    arguments = [document.as(Focus::Expression), query.as(Focus::Expression)]
    arguments << options if options
    Focus::StringExpression.new(Focus::FunctionExpression.new("ts_headline", arguments))
  end

  def ts_headline(
    config : Focus::StringExpression,
    document : Focus::StringExpression,
    query : Focus::PG::TsqueryExpression,
    options : Focus::StringExpression? = nil,
  ) : Focus::StringExpression
    arguments = [regconfig(config), document.as(Focus::Expression), query.as(Focus::Expression)]
    arguments << options if options
    Focus::StringExpression.new(Focus::FunctionExpression.new("ts_headline", arguments))
  end

  private def tsquery_function(name : String, query : Focus::StringExpression) : Focus::PG::TsqueryExpression
    expression = Focus::FunctionExpression.new(name, [query] of Focus::Expression)
    Focus::PG::TsqueryExpression.new(expression)
  end

  private def tsquery_function(
    name : String,
    config : Focus::CastExpression,
    query : Focus::StringExpression,
  ) : Focus::PG::TsqueryExpression
    expression = Focus::FunctionExpression.new(name, [config, query] of Focus::Expression)
    Focus::PG::TsqueryExpression.new(expression)
  end

  private def regconfig(config : Focus::StringExpression) : Focus::CastExpression
    Focus::PG.cast(config).as_type("REGCONFIG")
  end

  private def rank_function(name : String, arguments : Array(Focus::Expression)) : Focus::FloatExpression(Float32)
    Focus::FloatExpression(Float32).new(Focus::FunctionExpression.new(name, arguments))
  end
end
