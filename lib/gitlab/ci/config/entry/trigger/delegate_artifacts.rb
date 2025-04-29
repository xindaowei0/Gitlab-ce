# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        ##
        # Entry that represents the configuration for passing attributes to the downstream pipeline
        #
        class Trigger
          class DelegateArtifacts < ::Gitlab::Config::Entry::Simplifiable
            strategy :SimpleDelegation, if: ->(config) { config.is_a?(TrueClass) || config.is_a?(FalseClass) }
            strategy :JobListDelegation, if: ->(config) { config.is_a?(Array) }

            class SimpleDelegation < ::Gitlab::Config::Entry::Node
              include ::Gitlab::Config::Entry::Validatable

              validations do
                validates :config, boolean: true
              end
            end

            class JobListDelegation < ::Gitlab::Config::Entry::Node
              include ::Gitlab::Config::Entry::Validatable

              validations do
                validates :config,
                          array_of_strings: true
              end
            end

            class UnknownStrategy < ::Gitlab::Config::Entry::Node
              def errors
                ['config must be either boolean or list of strings']
              end
            end
          end
        end
      end
    end
  end
end
