# Renders a statement tree as SQL and collects bound parameters.
require "./sql_formatter/statements"
require "./sql_formatter/clauses"
require "./sql_formatter/expressions"
require "./sql_formatter/literals"
require "./sql_formatter/columns"
require "./sql_formatter/tables"
require "./sql_formatter/windows"
require "./sql_formatter/tokens"

class Focus::SqlFormatter < Focus::SqlVisitor
  WHITESPACE_BYTE = 32_u8

  enum StatementType
    SELECT_STMT_TYPE
    INSERT_STMT_TYPE
    UPDATE_STMT_TYPE
    DELETE_STMT_TYPE
    SET_STMT_TYPE
    LOCK_STMT_TYPE
    UNLOCK_STMT_TYPE
    WITH_STMT_TYPE
    EXPLAIN_STMT_TYPE
  end

  private property statement_type : StatementType?
  private getter sql_string_builder = String::Builder.new
  getter parameters = [] of DB::Any

  include Focus::SqlFormatting::Statements
  include Focus::SqlFormatting::Clauses
  include Focus::SqlFormatting::Expressions
  include Focus::SqlFormatting::Literals
  include Focus::SqlFormatting::Columns
  include Focus::SqlFormatting::Tables
  include Focus::SqlFormatting::Windows
  include Focus::SqlFormatting::Tokens

  # Returns the rendered SQL string.
  def to_sql : String
    sql_string_builder.to_s.strip
  end

  protected def visit_list(expressions : Array)
    expressions.each_with_index do |expression, idx|
      if idx > 0
        remove_last_blank
        write ", "
      end

      if expression.is_a?(Focus::BoolExpression)
        render_unwrapped(expression)
      else
        expression.accept(self)
      end
    end
  end

  protected def remove_last_blank
    sql_string_builder.chomp!(WHITESPACE_BYTE)
  end

  protected def write_placeholder
    write "? "
  end

  protected def write_identifier(name : String)
    if should_quote?(name)
      write quoted(name)
    else
      write name
    end
  end

  protected def write(str : String)
    sql_string_builder << str
  end

  protected def should_quote?(str : String)
    str.each_char_with_index do |char, idx|
      next if (char.number? && idx > 0) || char == '_'
      return true if !char.letter? || char.uppercase?
    end
    false
  end

  protected def quoted(str : String)
    %("#{str}")
  end

  protected def wrap_in_parens(&)
    write "("
    yield
    remove_last_blank
    write ") "
  end
end
