# frozen_string_literal: true

require_relative '../../tooling/danger/breaking_changes'

module Danger
  class BreakingChanges < ::Danger::Plugin
    # Include the helper code
    include Tooling::Danger::BreakingChanges
  end
end
