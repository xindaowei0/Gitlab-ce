# frozen_string_literal: true

FactoryBot.define do
  factory :description_version do
    description { generate(:title) }

    # rubocop: disable RSpec/FactoryBot/StrategyInCallback -- we need to conditionally create issue because only one issuable is allowed
    after(:build) do |description_version|
      description_version.issue = create(:issue) unless description_version.issuable
    end
    # rubocop: enable RSpec/FactoryBot/StrategyInCallback
  end
end
