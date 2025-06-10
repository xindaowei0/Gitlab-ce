# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GitlabSchema.types['Metadata'], feature_category: :not_owned do # rubocop:todo RSpec/FeatureCategory -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669
  specify { expect(described_class.graphql_name).to eq('Metadata') }
  specify { expect(described_class).to require_graphql_authorizations(:read_instance_metadata) }
end
