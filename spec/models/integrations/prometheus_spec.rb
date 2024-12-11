# frozen_string_literal: true

require 'spec_helper'

require 'googleauth'

RSpec.describe Integrations::Prometheus, feature_category: :observability do
  include ReactiveCachingHelpers

  it_behaves_like Integrations::Base::Monitoring
end
