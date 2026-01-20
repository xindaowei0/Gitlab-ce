# frozen_string_literal: true

# rubocop:disable Gitlab/NamespacedClass -- This is not domain specific.
module Gitlab
  class Deprecator
    class SignatureBuilder
      class << self
        # TODO: Encapsulate this somewhere else.
        def ignored_paths
          @ignored_paths ||= [
            Rails.root.join('vendor').to_s,
            Rails.root.join('tmp_gems_location').to_s,
            Rails.root.join('spec').to_s,
            Rails.root.join('ee/spec').to_s
          ].freeze
        end

        def internal?(source_path)
          in_app_dir?(source_path) && !ignored?(source_path)
        end

        def rspec?(source_path)
          source_path.starts_with?(ignored_paths[2]) || source_path.starts_with?(ignored_paths[3])
        end

        def factory?(source_path)
          source_path.starts_with?(Rails.root.join('spec/factories').to_s) ||
            source_path.starts_with?(Rails.root.join('ee/spec/factories').to_s)
        end

        private

        def in_app_dir?(source_path)
          source_path.starts_with?(Rails.root.to_s)
        end

        def ignored?(source_path)
          ignored_paths.any? { |ignored_path| source_path.starts_with?(ignored_path) }
        end
      end

      def initialize(bindings)
        @bindings = bindings
      end

      def signature
        @signature ||= signatures.uniq.reverse
      end

      private

      attr_reader :bindings

      delegate :ignored_paths, to: :'self.class', private: true

      def signatures
        bindings.each_with_object([]) do |binding, memo|
          if internal?(binding)
            signature = Signatures::ApplicationCode.new(binding).signature

            memo << signature if signature
          else
            memo << Signatures::ExternalCode.new(binding).signature if memo.empty?

            break memo
          end
        end
      end

      def internal?(binding)
        source_location = binding.source_location.first

        self.class.internal?(source_location)
      end
    end
  end
end
# rubocop:enable Gitlab/NamespacedClass
