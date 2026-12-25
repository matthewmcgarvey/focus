# SQLite JSON functions.
module Focus::SQLite::Dsl::JsonFunctions
  # Validates and minifies a JSON document.
  def json(value : Focus::Expression) : Focus::StringExpression
    json_document_function("json", [value] of Focus::Expression)
  end

  def json(value : String) : Focus::StringExpression
    json(json_string(value))
  end

  # Constructs a JSON array from the given SQL expressions.
  def json_array : Focus::StringExpression
    json_document_function("json_array", [] of Focus::Expression)
  end

  def json_array(*values : Focus::Expression) : Focus::StringExpression
    json_document_function("json_array", values.to_a)
  end

  # Constructs a JSON object from alternating key and value expressions.
  def json_object : Focus::StringExpression
    json_document_function("json_object", [] of Focus::Expression)
  end

  def json_object(*keys_and_values : Focus::Expression) : Focus::StringExpression
    if keys_and_values.size.odd?
      raise ArgumentError.new("json_object requires alternating key and value expressions")
    end

    json_document_function("json_object", keys_and_values.to_a)
  end

  # Aggregates values into a JSON array.
  def json_group_array(value : Focus::Expression) : Focus::StringExpression
    json_string_function("json_group_array", [value] of Focus::Expression)
  end

  # Aggregates key/value expressions into a JSON object.
  def json_group_object(key : Focus::Expression, value : Focus::Expression) : Focus::StringExpression
    json_string_function("json_group_object", [key, value] of Focus::Expression)
  end

  # Extracts a path from JSON. SQLite may return a string, number, boolean, or
  # JSON document, so the resulting expression intentionally has a dynamic type.
  def json_extract(value : Focus::Expression, path : Focus::Expression) : Focus::SQLite::JsonValueExpression
    json_value_function("json_extract", [value, path] of Focus::Expression)
  end

  def json_extract(value : Focus::Expression, path : String) : Focus::SQLite::JsonValueExpression
    json_extract(value, json_string(path))
  end

  # Returns the JSON type at the document root or at a path.
  def json_type(value : Focus::Expression) : Focus::StringExpression
    json_string_function("json_type", [value] of Focus::Expression)
  end

  def json_type(value : Focus::Expression, path : Focus::Expression) : Focus::StringExpression
    json_string_function("json_type", [value, path] of Focus::Expression)
  end

  def json_type(value : Focus::Expression, path : String) : Focus::StringExpression
    json_type(value, json_string(path))
  end

  # Tests whether a value contains valid JSON.
  def json_valid(value : Focus::Expression) : Focus::BoolExpression
    Focus::BoolExpression.new(json_function("json_valid", [value] of Focus::Expression))
  end

  # Returns the number of elements in a JSON array at the root or at a path.
  def json_array_length(value : Focus::Expression) : Focus::IntExpression(Int64)
    json_integer_function("json_array_length", [value] of Focus::Expression)
  end

  def json_array_length(value : Focus::Expression, path : Focus::Expression) : Focus::IntExpression(Int64)
    json_integer_function("json_array_length", [value, path] of Focus::Expression)
  end

  def json_array_length(value : Focus::Expression, path : String) : Focus::IntExpression(Int64)
    json_array_length(value, json_string(path))
  end

  # Quotes an SQL value as a JSON value.
  def json_quote(value : Focus::Expression) : Focus::StringExpression
    json_string_function("json_quote", [value] of Focus::Expression)
  end

  # Adds or replaces values at one or more JSON paths.
  def json_set(value : Focus::Expression, *path_values : Focus::Expression) : Focus::StringExpression
    json_path_value_function("json_set", value, path_values.to_a)
  end

  # Adds values only when their paths do not already exist.
  def json_insert(value : Focus::Expression, *path_values : Focus::Expression) : Focus::StringExpression
    json_path_value_function("json_insert", value, path_values.to_a)
  end

  # Replaces values only when their paths already exist.
  def json_replace(value : Focus::Expression, *path_values : Focus::Expression) : Focus::StringExpression
    json_path_value_function("json_replace", value, path_values.to_a)
  end

  # Removes one or more paths from a JSON document.
  def json_remove(value : Focus::Expression, *paths : Focus::Expression) : Focus::StringExpression
    paths = paths.to_a
    expressions = [value] of Focus::Expression
    expressions.concat(paths.select(Focus::Expression))
    json_document_function("json_remove", expressions)
  end

  # Applies a JSON MergePatch document.
  def json_patch(value : Focus::Expression, patch : Focus::Expression) : Focus::StringExpression
    json_document_function("json_patch", [value, patch] of Focus::Expression)
  end

  private def json_function(name : String, arguments : Array) : Focus::FunctionExpression
    Focus::FunctionExpression.new(name, arguments.select(Focus::Expression))
  end

  private def json_document_function(name : String, arguments : Array) : Focus::StringExpression
    Focus::StringExpression.new(json_function(name, arguments))
  end

  private def json_string_function(name : String, arguments : Array) : Focus::StringExpression
    json_document_function(name, arguments)
  end

  private def json_integer_function(name : String, arguments : Array) : Focus::IntExpression(Int64)
    Focus::IntExpression(Int64).new(json_function(name, arguments))
  end

  private def json_value_function(name : String, arguments : Array) : Focus::SQLite::JsonValueExpression
    Focus::SQLite::JsonValueExpression.new(json_function(name, arguments))
  end

  private def json_path_value_function(
    name : String,
    value : Focus::Expression,
    path_values : Array,
  ) : Focus::StringExpression
    if path_values.empty? || path_values.size.odd?
      raise ArgumentError.new("#{name} requires one or more path/value pairs")
    end

    expressions = [value] of Focus::Expression
    expressions.concat(path_values.select(Focus::Expression))
    json_document_function(name, expressions)
  end

  private def json_string(value : String) : Focus::StringExpression
    Focus::StringExpression.new(Focus::GenericValueExpression.new(value))
  end
end
