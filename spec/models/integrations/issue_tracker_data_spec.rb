# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Integrations::IssueTrackerData, feature_category: :not_owned do # rubocop:todo RSpec/FeatureCategory -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669
  it_behaves_like Integrations::BaseDataFields

  describe 'encrypted attributes' do
    subject { described_class.attr_encrypted_encrypted_attributes.keys }

    it { is_expected.to contain_exactly(:issues_url, :new_issue_url, :project_url) }
  end
end
