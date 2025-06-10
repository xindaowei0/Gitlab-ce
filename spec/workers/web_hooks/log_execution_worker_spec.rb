# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WebHooks::LogExecutionWorker, feature_category: :not_owned do # rubocop:todo RSpec/FeatureCategory -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669
  it_behaves_like 'worker with data consistency', described_class, data_consistency: :delayed
end
