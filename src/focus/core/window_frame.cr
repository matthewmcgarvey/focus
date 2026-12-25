# A boundary used to define a window frame.
class Focus::WindowFrameBound
  enum BoundType
    UNBOUNDED_PRECEDING
    PRECEDING
    CURRENT_ROW
    FOLLOWING
    UNBOUNDED_FOLLOWING
  end

  getter type : BoundType
  getter offset : Int32?

  def initialize(@type : BoundType, @offset : Int32? = nil)
    offset_required = type.preceding? || type.following?
    raise ArgumentError.new("this frame bound requires an offset") if offset_required && offset.nil?
    raise ArgumentError.new("this frame bound does not accept an offset") if !offset_required && offset
    raise ArgumentError.new("frame offsets must be non-negative") if offset && offset < 0
  end

  def self.unbounded_preceding : self
    new(BoundType::UNBOUNDED_PRECEDING)
  end

  def self.preceding(offset : Int32) : self
    new(BoundType::PRECEDING, offset)
  end

  def self.current_row : self
    new(BoundType::CURRENT_ROW)
  end

  def self.following(offset : Int32) : self
    new(BoundType::FOLLOWING, offset)
  end

  def self.unbounded_following : self
    new(BoundType::UNBOUNDED_FOLLOWING)
  end

  def position : Int64
    case type
    when BoundType::UNBOUNDED_PRECEDING
      Int64::MIN
    when BoundType::PRECEDING
      -required_offset.to_i64
    when BoundType::CURRENT_ROW
      0_i64
    when BoundType::FOLLOWING
      required_offset.to_i64
    when BoundType::UNBOUNDED_FOLLOWING
      Int64::MAX
    else
      raise "unreachable frame bound type"
    end
  end

  def to_sql : String
    case type
    when BoundType::UNBOUNDED_PRECEDING
      "UNBOUNDED PRECEDING"
    when BoundType::PRECEDING
      "#{required_offset} PRECEDING"
    when BoundType::CURRENT_ROW
      "CURRENT ROW"
    when BoundType::FOLLOWING
      "#{required_offset} FOLLOWING"
    when BoundType::UNBOUNDED_FOLLOWING
      "UNBOUNDED FOLLOWING"
    else
      raise "unreachable frame bound type"
    end
  end

  private def required_offset : Int32
    offset || raise "frame bound offset is missing"
  end
end

# A ROWS, RANGE, or GROUPS frame for a window.
class Focus::WindowFrame
  enum Mode
    ROWS
    RANGE
    GROUPS
  end

  getter mode : Mode
  getter start_bound : Focus::WindowFrameBound
  getter end_bound : Focus::WindowFrameBound

  def initialize(@mode : Mode, @start_bound : Focus::WindowFrameBound, @end_bound : Focus::WindowFrameBound)
    if start_bound.type.unbounded_following?
      raise ArgumentError.new("UNBOUNDED FOLLOWING cannot start a window frame")
    end
    if end_bound.type.unbounded_preceding?
      raise ArgumentError.new("UNBOUNDED PRECEDING cannot end a window frame")
    end
    if start_bound.position > end_bound.position
      raise ArgumentError.new("the start of a window frame must not be after its end")
    end
  end
end
