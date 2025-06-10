# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Integrations::MattermostSlashCommands, feature_category: :not_owned do # rubocop:todo RSpec/FeatureCategory -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669
  it_behaves_like Integrations::Base::SlashCommands
  it_behaves_like Integrations::Base::MattermostSlashCommands
end
