# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Header
        class Inputs
          class Validator
            def initialize(entries)
              @entries = entries
            end

            def validate!
              validate_undefined_input_references
              validate_circular_dependencies
            end

            private

            attr_reader :entries

            def validate_undefined_input_references
              defined_inputs = entries.keys.map(&:to_s)

              entries.each do |name, input|
                next unless input.input_rules

                input.input_rules.each_with_index do |rule, idx|
                  validate_rule_references(name, rule, idx, defined_inputs)
                end
              end
            end

            def validate_rule_references(input_name, rule, rule_index, defined_inputs)
              return unless rule[:if]

              referenced_inputs = extract_input_names_from(rule[:if])
              return unless referenced_inputs

              undefined_inputs = referenced_inputs - defined_inputs
              return if undefined_inputs.empty?

              entries[input_name].validator.errors.add(
                :config,
                "rule[#{rule_index}] references undefined inputs: #{undefined_inputs.join(', ')}"
              )
            end

            def validate_circular_dependencies
              dependency_graph = build_dependency_graph
              visited = Set.new

              dependency_graph.each_key do |input_name|
                next if visited.include?(input_name)
                next unless has_cycle?(input_name, dependency_graph, visited, Set.new)
                next if error_already_exists?(input_name)

                entries[input_name].validator.errors.add(:config, "circular dependency detected")
                break
              end
            end

            def error_already_exists?(input_name)
              entries[input_name].validator.messages.any? do |msg|
                msg.include?("circular dependency detected")
              end
            end

            def build_dependency_graph
              entries.transform_values do |input|
                get_input_dependencies(input)
              end
            end

            def get_input_dependencies(input)
              return [] unless input.input_rules

              input.input_rules.flat_map do |rule|
                next [] unless rule[:if]

                (extract_input_names_from(rule[:if]) || []).map(&:to_sym)
              end
            end

            def has_cycle?(node, graph, visited, stack)
              return true if stack.include?(node)
              return false if visited.include?(node)

              visited.add(node)
              stack.add(node)

              (graph[node] || []).each do |neighbor|
                return true if has_cycle?(neighbor, graph, visited, stack)
              end

              stack.delete(node)
              false
            end

            def extract_input_names_from(if_clause)
              statement = Gitlab::Ci::Pipeline::Expression::Statement.new(if_clause)
              statement.input_names
            rescue Gitlab::Ci::Pipeline::Expression::Statement::StatementError
              # Invalid expressions are caught by Rule entry validation
              nil
            end
          end
        end
      end
    end
  end
end
