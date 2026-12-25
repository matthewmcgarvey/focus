# Tokens handled by the shared SQL formatter.
module Focus::SqlFormatting
  module Tokens
    def visit_token(token : Focus::ColumnToken) : Nil
      write_identifier(token.column)
      write " "
    end

    def visit_token(token : Focus::Token) : Nil
      raise "should get here. implement #{token.class} handling"
    end
  end
end
