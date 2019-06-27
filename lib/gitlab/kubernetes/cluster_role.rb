# frozen_string_literal: true

module Gitlab
  module Kubernetes
    class ClusterRole
      attr_reader :name, :rules

      def initialize(name, rules)
        @name = name
        @rules = rules
      end

      def generate
        ::Kubeclient::Resource.new.tap do |resource|
          resource.metadata = { name: name }
          resource.rules = rules
        end
      end
    end
  end
end
