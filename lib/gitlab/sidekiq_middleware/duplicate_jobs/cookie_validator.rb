# frozen_string_literal: true

module Gitlab
  module SidekiqMiddleware
    module DuplicateJobs
      class CookieValidator
        SCHEMA = {
          'jid' => String,
          'offsets' => Hash,
          'wal_locations' => Hash,
          'existing_wal_locations' => Hash
        }.freeze

        # Maps values inside the cookie to respective proc
        CONVERTER = {
          Array => ->(val) { val.empty? ? {} : val }
        }.freeze

        def initialize(cookie)
          @cookie = cookie
        end

        # Lua (specifically lua-cmsgpack in Redis) converts empty hash into empty array.
        # We validate the cookie from duplicate job middleware to convert empty array back to empty hash.
        def validate!
          convert_values!

          cookie
        end

        private

        attr_accessor :cookie

        def convert_values!
          cookie.each do |key, val|
            next unless needs_conversion?(key, val)

            cookie[key] = CONVERTER[val.class].call(val)
          end
        end

        def needs_conversion?(key, val)
          expected_type = SCHEMA[key]
          return false unless expected_type

          !val.is_a?(expected_type) && CONVERTER.key?(val.class)
        end
      end
    end
  end
end
