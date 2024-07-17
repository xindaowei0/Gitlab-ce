# frozen_string_literal: true

require "spec_helper"

require_relative "../../../shared_examples/common_service"

RSpec.describe Gitlab::Cells::TopologyService::SequenceService do
  include_examples "a common service"
end
