# frozen_string_literal: true

FactoryBot.define do
  factory :personal_access_token do
    user
    organization
    sequence(:name) { |n| "PAT #{n}" }
    revoked { false }
    expires_at { 30.days.from_now }
    scopes { ['api'] }
    impersonation { false }

    after(:build) { |personal_access_token| personal_access_token.ensure_token }

    trait :impersonation do
      impersonation { true }
    end

    trait :revoked do
      revoked { true }
    end

    trait :expired do
      expires_at { 1.day.ago }
    end

    trait :invalid do
      token_digest { nil }
    end

    trait :admin_mode do
      before(:create) do |personal_access_token|
        personal_access_token.scopes.append(Gitlab::Auth::ADMIN_MODE_SCOPE) if personal_access_token.user.admin?
      end
    end

    trait :no_prefix do
      after(:build) { |personal_access_token| personal_access_token.set_token(Devise.friendly_token) }
    end

    trait :dependency_proxy_scopes do
      before(:create) do |personal_access_token|
        personal_access_token.scopes = (personal_access_token.scopes + Gitlab::Auth::REPOSITORY_SCOPES).uniq
      end
    end
  end

  factory :resource_access_token, parent: :personal_access_token do
    user { association :user, :project_bot }

    # rubocop:disable RSpec/FactoryBot/StrategyInCallback -- these are not direct associations of the factory created here
    after(:create) do |token|
      resource = create(:group)
      member = GroupMember.new(
        source: resource,
        member_namespace: resource,
        user: token.user,
        access_level: Gitlab::Access::DEVELOPER,
        expires_at: token.expires_at)
      # avoid validations: expires_at could be in the past
      member.save!(validate: false)

      previous_access_token = create(:personal_access_token, :revoked, user: token.user)
      token.previous_personal_access_token = previous_access_token
      # avoid changing updated_at
      token.save!(touch: false)
    end
    # rubocop:enable RSpec/FactoryBot/StrategyInCallback
  end
end
