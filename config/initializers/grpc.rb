# frozen_string_literal: true

require 'logger'

GRPC_LOGGER = Logger.new(Rails.root.join('log/grpc.log'))
GRPC_LOGGER.level = ENV['GRPC_LOG_LEVEL'].presence || 'WARN'
GRPC_LOGGER.progname = 'GRPC'

module GRPC
  def self.logger
    GRPC_LOGGER
  end

  # Required for `Gitlab::Seeder.parallel_each` which used seeding
  # development fixtures.
  def self.enable_fork_support!
    # Fork support does not work on non-Linux systems.
    return unless RbConfig::CONFIG['host_os'] == 'linux'

    ENV['GRPC_ENABLE_FORK_SUPPORT'] = '1'

    @fork_support_enabled = true
  end

  def self.fork_support_enabled?
    @fork_support_enabled
  end
end

# Production fixtures do not use `parallel_each`.
GRPC.enable_fork_support! unless Rails.env.production?
