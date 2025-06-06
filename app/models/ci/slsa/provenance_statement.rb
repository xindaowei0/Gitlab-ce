# frozen_string_literal: true

module Ci
  module Slsa
    class ProvenanceStatement
      include ActiveModel::Serializers::JSON

      class BuildDefinition
        attr_accessor :resolved_dependencies
      end

      class Predicate
        attr_accessor :build_definition
      end

      class ResourceDescriptor
        attr_accessor :name, :digest
      end

      attr_accessor :_type, :subject, :predicate_type, :predicate

      def attributes
        { 'subject' => nil, 'predicate' => nil }
      end
    end
  end
end
