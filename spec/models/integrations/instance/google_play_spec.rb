# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Integrations::Instance::GooglePlay, feature_category: :mobile_devops do
  it_behaves_like Integrations::Base::GooglePlay
end
