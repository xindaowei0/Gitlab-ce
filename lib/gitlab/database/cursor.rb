# frozen_string_literal: true

module Gitlab
  module Database
    class Cursor
      include Comparable

      attr_reader :columns, :ordering_key

      delegate :[], :values_at, to: :columns
      delegate :<=>, to: :ordering_key

      def initialize(args = {})
        args = {} if args.nil?
        @ordering_key = args.delete('ordering_key')
        @columns = args.with_indifferent_access

        update_ordering_key unless @ordering_key
      end

      def []=(key, value)
        @columns[key] = value

        update_ordering_key

        columns[key]
      end

      def as_json(...)
        columns.merge(ordering_key: ordering_key).as_json(...)
      end

      private

      def encode_int_for_ordering_key(int)
        max_size = (2**64).to_s.length
        int_as_hex = int.to_s
        int_as_hex.rjust(max_size, '0')
      end

      def encode_value(value)
        return encode_int_for_ordering_key(value) if value.is_a?(Integer)

        value
      end

      def update_ordering_key
        @ordering_key = columns.values.map { |value| encode_value(value) }.join('/')
      end
    end
  end
end
