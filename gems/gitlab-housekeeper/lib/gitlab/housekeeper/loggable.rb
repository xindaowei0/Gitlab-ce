# frozen_string_literal: true

module Gitlab
  module Housekeeper
    module Loggable
      # rubocop:disable Gitlab/ModuleWithInstanceVariables -- Use of ivars is intentional.
      def puts(*args)
        args = [nil] if args.empty?
        args.each { |arg| @logger << "#{arg}\n" }
      end

      def warn(*args)
        args = [nil] if args.empty?
        args.each { |arg| @logger.warn(arg.to_s) }
      end
      # rubocop:enable Gitlab/ModuleWithInstanceVariables
    end
  end
end
