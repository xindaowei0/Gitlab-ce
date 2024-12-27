# frozen_string_literal: true

module ActiveContext
  module Databases
    module Postgresql
      class Client
        include ActiveContext::Databases::Concerns::Client

        def initialize(options)
          @options = options
          @conn = PG.connect(options)
        end

        def search(_query)
          conn.exec("SELECT 1").to_a
        end

        private

        attr_reader :conn
      end
    end
  end
end
