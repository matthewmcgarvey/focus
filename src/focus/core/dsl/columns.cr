# Helpers for declaring typed table columns.
module Focus::Dsl::Columns
  # Creates an Int32 column.
  def int32_column(name : String) : Focus::IntColumn(Int32)
    Focus::IntColumn(Int32).new(name)
  end

  # Creates an Int64 column.
  def int64_column(name : String) : Focus::IntColumn(Int64)
    Focus::IntColumn(Int64).new(name)
  end

  # Creates a Float32 column.
  def float32_column(name : String) : Focus::FloatColumn(Float32)
    Focus::FloatColumn(Float32).new(name)
  end

  # Creates a Float64 column.
  def float64_column(name : String) : Focus::FloatColumn(Float64)
    Focus::FloatColumn(Float64).new(name)
  end

  # Creates a boolean column.
  def bool_column(name : String) : Focus::BoolColumn
    Focus::BoolColumn.new(name)
  end

  # Creates a string column.
  def string_column(name : String) : Focus::StringColumn
    Focus::StringColumn.new(name)
  end

  # Creates a date column.
  def date_column(name : String) : Focus::DateColumn
    Focus::DateColumn.new(name)
  end

  # Creates a timestamp column without a time zone.
  def timestamp_column(name : String) : Focus::TimestampColumn
    Focus::TimestampColumn.new(name)
  end

  # Creates a timestamp-with-time-zone column.
  def timestamptz_column(name : String) : Focus::TimestampTzColumn
    Focus::TimestampTzColumn.new(name)
  end

  # Creates a time-of-day column.
  def time_column(name : String) : Focus::TimeColumn
    Focus::TimeColumn.new(name)
  end

  # Creates an interval column.
  def interval_column(name : String) : Focus::IntervalColumn
    Focus::IntervalColumn.new(name)
  end

  # Creates a JSONB column.
  def jsonb_column(name : String) : Focus::JsonbColumn
    Focus::JsonbColumn.new(name)
  end
end
