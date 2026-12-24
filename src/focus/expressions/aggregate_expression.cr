class Focus::AggregateExpression < Focus::Expression
  enum AggregateType
    MIN
    MAX
    AVG
    SUM
    COUNT
    ARRAY_AGG
  end

  getter type : AggregateType
  getter argument : Focus::Expression
  getter? distinct : Bool
  getter filter : Focus::BoolExpression?

  def initialize(
    type : String,
    @argument : Focus::Expression,
    @distinct : Bool = false,
    @filter : Focus::BoolExpression? = nil,
  )
    @type = AggregateType.parse(type)
    if distinct && argument.is_a?(Focus::WildcardExpression)
      raise ArgumentError.new("DISTINCT cannot be used with a wildcard aggregate argument")
    end
  end
end
