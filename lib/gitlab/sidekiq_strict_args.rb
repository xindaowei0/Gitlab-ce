# frozen_string_literal: true

module Gitlab
  # See https://gitlab.com/groups/gitlab-org/-/epics/11258
  module SidekiqStrictArgs
    TODO_YAML = File.expand_path('sidekiq_strict_args_todo.yml', __dir__)

    def self.setup
      # Sidekiq's `strict_args!` raises an exception by default in 7.0
      # https://github.com/sidekiq/sidekiq/blob/31bceff64e10d501323bc06ac0552652a47c082e/docs/7.0-Upgrade.md?plain=1#L59
      # We set :raise in development/test to pick out new workers that try to serialise complex args.
      # Fallback to :warn for known workers if they are part of the TODO list.
      strict_args_mode = Gitlab.dev_or_test_env? ? :raise : false
      Sidekiq.strict_args!(strict_args_mode)

      ::Sidekiq::JobUtil.prepend VerifyJsonPatch if Gitlab.dev_or_test_env?
    end

    def self.todo?(job_class)
      @todo ||= YAML.safe_load_file(TODO_YAML).to_set
      @todo.include?(job_class.to_s)
    end

    module VerifyJsonPatch
      # Checksum of vendor/gems/sidekiq/lib/sidekiq/job_util.rb
      FILE = File.expand_path('../../vendor/gems/sidekiq/lib/sidekiq/job_util.rb', __dir__)
      SHA256 = '085737de2b0dc5591c7bda28093717eb38b802654d18c04d6e5422d897fa5af7'

      def self.prepended(_base)
        actual = Digest::SHA256.file(FILE).hexdigest

        return if actual == SHA256

        raise <<~MESSAGE
          File checksum of `#{FILE}` has changed!
            Expected: #{SHA256}
              Actual: #{actual}

          The patch for `verify_json` needs to be reviewed and updated along with the checksum.
        MESSAGE
      end

      # Redefined from vendor/gems/sidekiq/lib/sidekiq/job_util.rb
      # rubocop:disable Lint/AssignmentInCondition, Naming/HeredocDelimiterNaming -- Keep the patch as little as possible
      def verify_json(item)
        job_class = item["wrapped"] || item["class"]
        args = item["args"]
        mode = Sidekiq::Config::DEFAULTS[:on_complex_arguments]

        return unless mode == :raise || mode == :warn

        if (unsafe_item = json_unsafe?(args))
          # Patch start
          mode = :warn if ::Gitlab::SidekiqStrictArgs.todo?(job_class)
          # Patch end

          msg = <<~EOM
            Job arguments to #{job_class} must be native JSON types, but #{unsafe_item.inspect} is a #{unsafe_item.class}.
            See https://github.com/sidekiq/sidekiq/wiki/Best-Practices
            To disable this error, add `Sidekiq.strict_args!(false)` to your initializer.
          EOM

          raise(ArgumentError, msg) if mode == :raise

          warn(msg)
        end
      end
      # rubocop:enable Lint/AssignmentInCondition, Naming/HeredocDelimiterNaming
    end
  end
end
