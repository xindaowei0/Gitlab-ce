# frozen_string_literal: true

FactoryBot.define do
  factory :duo_catalog_server_version, class: 'DuoCatalogServerVersion' do
    version_string { "v#{Faker::App.semantic_version}" }
    release_date { Time.current }
    is_latest { false }
    definition { { name: "Server Definition", version: version_string }.to_json }

    association :duo_catalog_server

    trait :latest do
      is_latest { true }
    end
  end
end
