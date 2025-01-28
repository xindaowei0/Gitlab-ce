# frozen_string_literal: true

module ActiveContext
  module Concerns
    module ReferenceUtils
      def delimit(string)
        string.split(self::DELIMITER)
      end

      def join_delimited(array)
        array.join(self::DELIMITER)
      end

      def ref_klass(string)
        "#{ref_module}::#{delimit(string).second}".safe_constantize
      end

      def ref_module
        to_s.pluralize
      end
    end
  end
end
