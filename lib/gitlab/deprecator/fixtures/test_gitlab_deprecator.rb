# frozen_string_literal: true

# rubocop:disable Gitlab/NamespacedClass -- This is not domain specific.
module Gitlab
  class Deprecator
    module Fixtures
      class TestGitlabDeprecator
        extend Dsl

        gl_deprecate :deprecated_instance_method, reference: 'https://gitlab.com'

        def deprecated_instance_method
          true
        end

        def method_calling_deprecated_method
          deprecated_instance_method
        end

        class << self
          extend Dsl

          gl_deprecate :deprecated_singleton_method, reference: 'https://gitlab.com'

          def deprecated_singleton_method
            true
          end

          def method_calling_deprecated_singleton_method
            deprecated_singleton_method
          end
        end

        self.method_calling_deprecated_singleton_method
      end
    end
  end
end
# rubocop:enable Gitlab/NamespacedClass
