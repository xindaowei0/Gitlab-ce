# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        ##
        # Entry that represents the path to be published with Pages.
        #
        class Publish < ::Gitlab::Config::Entry::Node
          include ::Gitlab::Config::Entry::Validatable

          validations do
            validates :config, type: String
            validates :config, format: {
              without: %r{\A/},
              message: 'cannot have a leading slash'
            }, if: -> { config.present? }
          end

          def self.default
            'public'
          end
        end
      end
    end
  end
end
