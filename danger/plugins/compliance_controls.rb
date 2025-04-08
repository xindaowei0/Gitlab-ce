# frozen_string_literal: true

require_relative '../../tooling/danger/compliance_controls'

module Danger
  class ComplianceControls < ::Danger::Plugin
    include Tooling::Danger::ComplianceControls
  end
end
