# frozen_string_literal: true

module Gitlab
  module Database
    module Type
      class Cursor < ActiveModel::Type::Value
        def type
          :jsonb
        end

        def cast(value)
          return value if value.is_a?(Gitlab::Database::Cursor)
          return Gitlab::Database::Cursor.new(value) if value.is_a?(Hash)

          super
        end

        def deserialize(value)
          if value.is_a?(String)
            Gitlab::Database::Cursor.new(::ActiveSupport::JSON.decode(value))
          else
            super
          end
        rescue ::ActiveSupport::JSON.parse_error
          Gitlab::Database::Cursor.new
        end

        def serialize(value)
          case value
          when Hash, Gitlab::Database::Cursor
            ::ActiveSupport::JSON.encode(value)
          else
            super
          end
        end
      end
    end
  end
end
