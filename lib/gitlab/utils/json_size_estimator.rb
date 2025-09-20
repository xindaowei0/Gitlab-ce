# frozen_string_literal: true

module Gitlab
  module Utils
    # This class estimates the JSON blob byte size of a ruby object using as
    # little allocations as possible.
    # The estimation should be quite accurate when using simple objects.
    #
    # Example:
    #
    # Gitlab::Utils::JsonSizeEstimator.estimate(["a", { b: 12, c: nil }])
    # Gitlab::Utils::JsonSizeEstimator.estimate(data, max_size: 1024) # aborts early if estimate > 1024
    class JsonSizeEstimator
      ARRAY_BRACKETS_SIZE = 2 # []
      OBJECT_BRACKETS_SIZE = 2 # {}
      DOUBLEQUOTE_SIZE = 2 # ""
      COLON_SIZE = 1 # : character size from {"a": 1}
      MINUS_SIGN_SIZE = 1 # - character size from -1
      NULL_SIZE = 4 # null

      SizeExceededError = Class.new(StandardError)

      class << self
        # Returns: integer (number of bytes)
        # Raises SizeExceededError if max_size is provided and estimate exceeds it
        def estimate(object, max_size: nil)
          new(max_size: max_size).estimate(object)
        end
      end

      def initialize(max_size: nil)
        @max_size = max_size
        @current_size = 0
      end

      def estimate(object)
        estimate_helper(object)
      end

      private

      def estimate_helper(object)
        size = case object
               when Hash
                 estimate_hash(object)
               when Array
                 estimate_array(object)
               when String
                 estimate_string(object)
               when Integer
                 estimate_integer(object)
               when Float
                 estimate_float(object)
               when DateTime, Time
                 estimate_time(object)
               when NilClass
                 NULL_SIZE
               else
                 # might be incorrect, but #to_s is safe, #to_json might be disabled for some objects: User
                 estimate_string(object.to_s)
               end

        check_size_limit!(size)
        size
      end

      def check_size_limit!(additional_size)
        return unless @max_size

        @current_size += additional_size
        return unless @current_size > @max_size

        raise SizeExceededError,
          "Estimated JSON size (#{@current_size}) exceeds limit (#{@max_size})"
      end

      def estimate_hash(hash)
        size = OBJECT_BRACKETS_SIZE
        item_count = 0

        hash.each do |key, value|
          item_count += 1

          key_size = estimate_helper(key.to_s)
          value_size = estimate_helper(value)
          size += key_size + COLON_SIZE + value_size
        end

        size + comma_count(item_count)
      end

      def estimate_array(array)
        size = ARRAY_BRACKETS_SIZE
        item_count = 0

        array.each do |item|
          item_count += 1

          size += estimate_helper(item)
        end

        size + comma_count(item_count)
      end

      def estimate_string(string)
        string.bytesize + DOUBLEQUOTE_SIZE
      end

      def estimate_float(float)
        float.to_s.bytesize
      end

      def estimate_integer(integer)
        if integer > 0
          integer_string_size(integer)
        elsif integer < 0
          integer_string_size(integer.abs) + MINUS_SIGN_SIZE
        else # 0
          1
        end
      end

      def estimate_time(time)
        time.to_json.size
      end

      def integer_string_size(integer)
        Math.log10(integer).floor + 1
      end

      def comma_count(item_count)
        item_count == 0 ? 0 : item_count - 1
      end
    end
  end
end
