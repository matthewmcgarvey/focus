# SQLite JSON functions.
module Focus::SQLite::Dsl::JsonFunctions
  # Validates and minifies a JSON document.
  def json(value : Focus::Expression) : Focus::StringExpression
    json_document_function("json", [value] of Focus::Expression)
  end

  def json(value : String) : Focus::StringExpression
    json(json_string(value))
  end

  # Converts valid JSON text or JSONB to SQLite's opaque JSONB BLOB format.
  def jsonb(value : Focus::Expression) : Focus::SQLite::JsonbExpression
    jsonb_document_function("jsonb", [value] of Focus::Expression)
  end

  def jsonb(value : String) : Focus::SQLite::JsonbExpression
    jsonb(json_string(value))
  end

  # Constructs a JSON array from the given SQL expressions.
  def json_array : Focus::StringExpression
    json_document_function("json_array", [] of Focus::Expression)
  end

  # Constructs a JSONB array from the given SQL expressions.
  def jsonb_array : Focus::SQLite::JsonbExpression
    jsonb_document_function("jsonb_array", [] of Focus::Expression)
  end

  def jsonb_array(*values : Focus::Expression) : Focus::SQLite::JsonbExpression
    jsonb_document_function("jsonb_array", values.to_a)
  end

  def json_array(*values : Focus::Expression) : Focus::StringExpression
    json_document_function("json_array", values.to_a)
  end

  # Constructs a JSON object from alternating key and value expressions.
  def json_object : Focus::StringExpression
    json_document_function("json_object", [] of Focus::Expression)
  end

  # Constructs a JSONB object from alternating key and value expressions.
  def jsonb_object : Focus::SQLite::JsonbExpression
    jsonb_document_function("jsonb_object", [] of Focus::Expression)
  end

  def json_object(*keys_and_values : Focus::Expression) : Focus::StringExpression
    validate_json_object_arguments(keys_and_values.size)
    json_document_function("json_object", keys_and_values.to_a)
  end

  def jsonb_object(*keys_and_values : Focus::Expression) : Focus::SQLite::JsonbExpression
    validate_json_object_arguments(keys_and_values.size)
    jsonb_document_function("jsonb_object", keys_and_values.to_a)
  end

  # Aggregates values into a JSON array.
  def json_group_array(value : Focus::Expression) : Focus::StringExpression
    json_string_function("json_group_array", [value] of Focus::Expression)
  end

  # Aggregates key/value expressions into a JSON object.
  def json_group_object(key : Focus::Expression, value : Focus::Expression) : Focus::StringExpression
    json_string_function("json_group_object", [key, value] of Focus::Expression)
  end

  # Aggregates values into an SQLite JSONB array.
  def jsonb_group_array(value : Focus::Expression) : Focus::SQLite::JsonbExpression
    jsonb_document_function("jsonb_group_array", [value] of Focus::Expression)
  end

  # Aggregates key/value expressions into an SQLite JSONB object.
  def jsonb_group_object(key : Focus::Expression, value : Focus::Expression) : Focus::SQLite::JsonbExpression
    jsonb_document_function("jsonb_group_object", [key, value] of Focus::Expression)
  end

  # Extracts a path from JSON. SQLite may return a string, number, boolean, or
  # JSON document, so the resulting expression intentionally has a dynamic type.
  def json_extract(
    value : Focus::Expression,
    path : Focus::Expression,
    *more_paths : Focus::Expression,
  ) : Focus::SQLite::JsonValueExpression
    expressions = [value, path] of Focus::Expression
    expressions.concat(more_paths.to_a.select(Focus::Expression))
    json_value_function("json_extract", expressions)
  end

  def json_extract(value : Focus::Expression, path : String) : Focus::SQLite::JsonValueExpression
    json_value_function("json_extract", [value, json_string(path)] of Focus::Expression)
  end

  # Extracts a path from JSONB, returning scalars as SQLite values and
  # objects/arrays as JSONB.
  def jsonb_extract(
    value : Focus::Expression,
    path : Focus::Expression,
    *more_paths : Focus::Expression,
  ) : Focus::SQLite::JsonValueExpression
    expressions = [value, path] of Focus::Expression
    expressions.concat(more_paths.to_a.select(Focus::Expression))
    json_value_function("jsonb_extract", expressions)
  end

  def jsonb_extract(value : Focus::Expression, path : String) : Focus::SQLite::JsonValueExpression
    json_value_function("jsonb_extract", [value, json_string(path)] of Focus::Expression)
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

  # Validates JSON using SQLite's JSON/JSONB validation flags.
  def json_valid(value : Focus::Expression, flags : Focus::Expression) : Focus::BoolExpression
    Focus::BoolExpression.new(json_function("json_valid", [value, flags] of Focus::Expression))
  end

  def json_valid(value : Focus::Expression, flags : Int32) : Focus::BoolExpression
    json_valid(value, Focus::SQLite.int32(flags))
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

  # Adds or replaces values at one or more JSONB paths.
  def jsonb_set(value : Focus::Expression, *path_values : Focus::Expression) : Focus::SQLite::JsonbExpression
    jsonb_path_value_function("jsonb_set", value, path_values.to_a)
  end

  # Adds values only when their paths do not already exist.
  def json_insert(value : Focus::Expression, *path_values : Focus::Expression) : Focus::StringExpression
    json_path_value_function("json_insert", value, path_values.to_a)
  end

  # Inserts values into JSON arrays at the indexed paths (SQLite 3.53+).
  def json_array_insert(value : Focus::Expression, *path_values : Focus::Expression) : Focus::StringExpression
    json_path_value_function("json_array_insert", value, path_values.to_a)
  end

  # Adds values only when their JSONB paths do not already exist.
  def jsonb_insert(value : Focus::Expression, *path_values : Focus::Expression) : Focus::SQLite::JsonbExpression
    jsonb_path_value_function("jsonb_insert", value, path_values.to_a)
  end

  # Replaces values only when their paths already exist.
  def json_replace(value : Focus::Expression, *path_values : Focus::Expression) : Focus::StringExpression
    json_path_value_function("json_replace", value, path_values.to_a)
  end

  # Replaces values only when their JSONB paths already exist.
  def jsonb_replace(value : Focus::Expression, *path_values : Focus::Expression) : Focus::SQLite::JsonbExpression
    jsonb_path_value_function("jsonb_replace", value, path_values.to_a)
  end

  # Inserts values into JSON arrays at the indexed paths (SQLite 3.53+).
  def jsonb_array_insert(value : Focus::Expression, *path_values : Focus::Expression) : Focus::SQLite::JsonbExpression
    jsonb_path_value_function("jsonb_array_insert", value, path_values.to_a)
  end

  # Removes one or more paths from a JSON document.
  def json_remove(value : Focus::Expression, *paths : Focus::Expression) : Focus::StringExpression
    paths = paths.to_a
    expressions = [value] of Focus::Expression
    expressions.concat(paths.select(Focus::Expression))
    json_document_function("json_remove", expressions)
  end

  # Removes paths from JSONB and converts the result back to JSONB. SQLite has
  # no jsonb_remove() function, so this composes json_remove() with jsonb().
  def jsonb_remove(value : Focus::Expression, *paths : Focus::Expression) : Focus::SQLite::JsonbExpression
    expressions = [value] of Focus::Expression
    expressions.concat(paths.to_a.select(Focus::Expression))
    jsonb_document_function("jsonb", [
      json_document_function("json_remove", expressions),
    ] of Focus::Expression)
  end

  # Applies a JSON MergePatch document.
  def json_patch(value : Focus::Expression, patch : Focus::Expression) : Focus::StringExpression
    json_document_function("json_patch", [value, patch] of Focus::Expression)
  end

  # Applies an RFC-7396 MergePatch to a JSONB document.
  def jsonb_patch(value : Focus::Expression, patch : Focus::Expression) : Focus::SQLite::JsonbExpression
    jsonb_document_function("jsonb_patch", [value, patch] of Focus::Expression)
  end

  private def json_function(name : String, arguments : Array) : Focus::FunctionExpression
    Focus::FunctionExpression.new(name, arguments.select(Focus::Expression))
  end

  private def json_document_function(name : String, arguments : Array) : Focus::StringExpression
    Focus::StringExpression.new(json_function(name, arguments))
  end

  private def jsonb_document_function(name : String, arguments : Array) : Focus::SQLite::JsonbExpression
    Focus::SQLite::JsonbExpression.new(json_function(name, arguments))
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

  private def jsonb_path_value_function(
    name : String,
    value : Focus::Expression,
    path_values : Array,
  ) : Focus::SQLite::JsonbExpression
    if path_values.empty? || path_values.size.odd?
      raise ArgumentError.new("#{name} requires one or more path/value pairs")
    end

    expressions = [value] of Focus::Expression
    expressions.concat(path_values.select(Focus::Expression))
    jsonb_document_function(name, expressions)
  end

  private def validate_json_object_arguments(argument_count : Int32) : Nil
    if argument_count.odd?
      raise ArgumentError.new("json_object requires alternating key and value expressions")
    end
  end

  private def json_string(value : String) : Focus::StringExpression
    Focus::StringExpression.new(Focus::GenericValueExpression.new(value))
  end
end
