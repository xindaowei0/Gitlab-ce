# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Integrations::Instance::Buildkite, :use_clean_rails_memory_store_caching, feature_category: :integrations do
  let_it_be(:project) { nil }

  it_behaves_like Integrations::Base::Buildkite
end
