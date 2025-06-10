# frozen_string_literal: true

require "spec_helper"

RSpec.describe Integrations::Pumble, feature_category: :not_owned do # rubocop:todo RSpec/FeatureCategory -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669
  it_behaves_like Integrations::HasAvatar

  it_behaves_like "chat integration", "Pumble" do
    let(:client_arguments) { webhook_url }
    let(:payload) do
      {
        text: be_present
      }
    end
  end
end
