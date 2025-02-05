# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Integrations::Jira, feature_category: :integrations do
  it_behaves_like Integrations::Base::Jira
end
