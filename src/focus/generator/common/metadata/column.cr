module Focus::Generator
  module Metadata
    class Column
      class DataType
        getter name : String
        getter kind : String
        getter? unsigned : Bool
        getter dimensions : Int32

        def initialize(@name, @kind, @unsigned, @dimensions = 0)
        end

        def array? : Bool
          dimensions > 0
        end

        def enum? : Bool
          kind == "enum"
        end
      end

      getter name : String
      getter? primary_key : Bool
      getter? nullable : Bool
      getter? generated : Bool
      getter? has_default : Bool
      getter data_type : DataType
      getter comment : String?

      def initialize(@name, @primary_key, @nullable, @generated, @has_default, @data_type, @comment = nil)
      end
    end
  end
end
