# Literals handled by the shared SQL formatter.
module Focus::SqlFormatting
  module Literals
    def visit_literal(literal : Focus::JsonbLiteral) : Nil
      write_placeholder
      parameters << literal.value.to_json
    end

    def visit_literal(literal : Focus::Parameter) : Nil
      if !literal.is_a?(Focus::ArrayLiteral)
        write_placeholder
        parameters << literal.value
      end
    end
  end
end
