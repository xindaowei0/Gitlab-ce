# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::BaseArgument, feature_category: :not_owned do # rubocop:todo RSpec/FeatureCategory -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669
  include_examples 'Gitlab-style deprecations' do
    let_it_be(:field) do
      Types::BaseField.new(name: 'field', type: String, null: true)
    end

    def subject(args = {})
      base_args = { name: 'test', type: String, required: false, owner: field }
      described_class.new(**base_args.merge(args))
    end
  end
end
