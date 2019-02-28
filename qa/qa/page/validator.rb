module QA
  module Page
    class Validator
      ValidationError = Class.new(StandardError)

      Error = Struct.new(:page, :message) {
        def to_s
          "Error: #{page} - #{message}"
        end
      }

      def initialize(constant)
        @module = constant
      end

      def constants
        @consts ||= @module.constants.map { |const|
          @module.const_get(const)
        }
      end

      def descendants
        @descendants ||= constants.map { |const|
          case const
          when Class
            const if const < Page::Base
          when Module
            Page::Validator.new(const).descendants
          end
        }

        @descendants.flatten.compact
      end

      def errors
        [].tap do |errors|
          descendants.each do |page|
            page.errors.each do |message|
              errors.push(Error.new(page.name, message))
            end
          end
        end
      end

      def validate!
        return if errors.none?

        raise ValidationError, "Page views / elements validation error!"
      end
    end
  end
end
