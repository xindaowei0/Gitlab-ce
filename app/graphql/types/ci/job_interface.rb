# frozen_string_literal: true

module Types
  module Ci
    module JobInterface
      include BaseInterface

      graphql_name 'CiJobInterface'

      field_class ::Types::Ci::JobBaseField

      include CommonJobFields

      connection_type_class Types::LimitedCountableConnectionType

      def self.resolve_type(_object, _context)
        JobType
      end
    end
  end
end

Types::Ci::JobInterface.prepend_mod
