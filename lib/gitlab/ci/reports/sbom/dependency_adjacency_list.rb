# frozen_string_literal: true

module Gitlab
  module Ci
    module Reports
      module Sbom
        class DependencyAdjacencyList
          def initialize
            @adjacency_list = Hash.new { |hash, key| hash[key] = [] }
            @component_info = {}
          end

          def add_edge(parent, child)
            adjacency_list[child] << parent
          end

          def add_component_info(ref, name, version)
            component_info[ref] = { name: name, version: version }
          end

          def get_ancestors(child)
            get_ancestors_ref(child).filter_map do |ancestor_ref|
              component_info[ancestor_ref]
            end
          end

          private

          def get_ancestors_ref(child)
            adjacency_list[child]
          end

          attr_reader :adjacency_list, :component_info
        end
      end
    end
  end
end
