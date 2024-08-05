# frozen_string_literal: true

module Gitlab
  module Usage
    module Metrics
      module Instrumentations
        class InstanceFeatureFlagsMetric < GenericMetric
          value do
            definitions = ::Feature::Definition.definitions.values.map(&:to_h)
            instance_ffs = Feature.all

            instance_ffs.map do |ff|
              {
                name: ff.name.to_s,
                status: ff.state.to_s,
                type: ff_type(ff, definitions),
                actor_counts: parse_actors(actors(ff))
              }
            end
          end

          def actors(ff)
            ff.gates.filter { |g| g.name == :actor }.map do |gate|
              # in Flipper 0.26.1, they removed two GateValues#[] method calls for performance reasons
              # https://github.com/flippercloud/flipper/pull/706/commits/ed914b6adc329455a634be843c38db479299efc7
              # https://github.com/flippercloud/flipper/commit/eee20f3ae278d168c8bf70a7a5fcc03bedf432b5
              ff.gate_values.send(gate.key) # rubocop:disable GitlabSecurity/PublicSend -- see above
            end
          end

          def parse_actors(actors)
            actor_types = actors.to_a.flat_map do |actor|
              actor.to_a.map { |e| e.downcase.split(':').first }
            end

            actor_types.uniq.to_h do |actor_type|
              ["#{actor_type}s", actor_types.count { |actor| actor == actor_type }]
            end
          end

          def ff_type(ff, definitions)
            definition = definitions.find { |d| d[:name] == ff.key }
            definition.present? ? definition[:type] : 'unknown'
          end
        end
      end
    end
  end
end
