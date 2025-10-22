# frozen_string_literal: true

FactoryBot.define do
  factory :project_repository do
    project { association(:project_with_repo) }

    sequence(:disk_path) { |n| "@hashed/unique_#{n}_#{SecureRandom.hex(8)}" }

    after(:build) do |project_repository, _|
      project_repository.shard_name = project_repository.project.repository_storage
    end
  end
end
