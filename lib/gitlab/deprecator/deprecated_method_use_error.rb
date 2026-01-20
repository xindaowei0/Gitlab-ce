# frozen_string_literal: true

# rubocop:disable Gitlab/NamespacedClass -- This is not domain specific.
module Gitlab
  class Deprecator
    class DeprecatedMethodUseError < RuntimeError
      def initialize(method_signature, stacktrace, reference)
        super <<~ERR
          `#{method_signature}` method is deprecated and will be removed soon.

          Using this method is strongly discouraged, as it introduces additional technical
          debt that will need to be addressed later.

          See #{reference} for more information.

          If you believe this usage is essential and provides sufficient value to justify
          the added technical debt, please update `gl_deprecations.yml` with the following
          stack trace signature. Be aware that this is only a short-term allowance; the
          technical debt introduced here must be addressed and removed promptly.

          #{stacktrace.inspect}
        ERR
      end
    end
  end
end
# rubocop:enable Gitlab/NamespacedClass
