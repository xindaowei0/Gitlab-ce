# frozen_string_literal: true

module QA
  module Runtime
    module Namespace
      extend self

      def time
        @time ||= Time.now
      end

      def name
        Env.namespace_name || "qa-test-#{time.strftime('%Y-%m-%d-%H-%M-%S')}-#{SecureRandom.hex(8)}"
      end

      def path
        "#{sandbox_name}/#{name}"
      end

      def sandbox_name
        # Live environments require to use predefined top level groups due to restriction of not being able to
        # fabricate them via api
        if Env.running_on_dot_com?
          Env.sandbox_name || "gitlab-qa-sandbox-group-#{Time.now.wday + 1}"
        else
          "gitlab-qa-sandbox-group-#{time.strftime('%Y-%m-%d-%H-%M-%S')}-#{SecureRandom.hex(8)}"
        end
      end
    end
  end
end
