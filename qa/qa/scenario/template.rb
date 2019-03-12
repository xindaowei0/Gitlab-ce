module QA
  module Scenario
    class Template
      class << self
        def perform(*args)
          new.tap do |scenario|
            yield scenario if block_given?
            break scenario.perform(*args)
          end
        end

        def tags(*tags)
          @tags = tags
        end

        def focus
          @tags.to_a
        end
      end

      def perform(options, *rspec_options)
        address = options.key?(:gitlab_address) ? options[:gitlab_address] : rspec_options.shift

        raise ::ArgumentError, "The address provided is not valid: #{address}" unless Runtime::Address.valid?(address)

        Runtime::Scenario.define(:gitlab_address, address)

        ##
        # Perform before hooks, which are different for CE and EE
        #
        Runtime::Release.perform_before_hooks

        Runtime::Feature.enable(options[:enable_feature]) if options.key?(:enable_feature)

        Specs::Runner.perform do |specs|
          specs.tty = true
          specs.tags = self.class.focus
          specs.options = rspec_options if rspec_options.any?
        end
      ensure
        Runtime::Feature.disable(options[:enable_feature]) if options.key?(:enable_feature)
      end
    end
  end
end
