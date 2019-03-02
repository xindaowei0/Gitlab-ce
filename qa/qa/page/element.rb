module QA
  module Page
    class Element
      attr_reader :name, :attributes

      def initialize(name, *options)
        @name = name
        @attributes = { pattern: selector }
        options.flatten!

        options.each do |option|
          # disect the options

          if option.is_a?(String) || option.is_a?(Regexp)
            @attributes[:pattern] = option
          end

          option.each { |k, v| @attributes[k] = v } if option.is_a? Hash
        end
      end

      def selector
        "qa-#{@name.to_s.tr('_', '-')}"
      end

      def required?
        @attributes[:required] || false
      end

      def selector_css
        ".#{selector}"
      end

      def expression
        if @attributes[:pattern].is_a?(String)
          @_regexp ||= Regexp.new(Regexp.escape(@attributes[:pattern]))
        else
          @attributes[:pattern]
        end
      end

      def matches?(line)
        !!(line =~ expression)
      end
    end
  end
end
