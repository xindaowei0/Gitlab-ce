# frozen_string_literal: true

FactoryBot.define do
  factory :duo_catalog_server, class: 'DuoCatalogServer' do
    server_id { SecureRandom.uuid }
    server_name { "Server-#{SecureRandom.hex(4)}" }
    description { "Description for #{server_name}" }
    repository { "https://gitlab.com/#{server_name.downcase}" }
    server_type { "api" }

    association :organization, factory: :organization

    trait :with_versions do
      after(:create) do |server|
        create(:duo_catalog_server_version, duo_catalog_server: server, is_latest: true)
        create(:duo_catalog_server_version, duo_catalog_server: server, is_latest: false)
      end
    end
  end
end
