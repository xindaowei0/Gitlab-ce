# frozen_string_literal: true

require_relative '../../tooling/danger/remote_development'

module Danger
  class RemoteDevelopment < ::Danger::Plugin
    include Tooling::Danger::RemoteDevelopment
  end
end
