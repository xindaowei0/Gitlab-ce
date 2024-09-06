# frozen_string_literal: true

FactoryBot.define do
  factory :backup_options, class: 'Gitlab::Backup::Cli::Options' do
    force { [false, true].sample }
    incremental { [false, true].sample }
    max_parallelism { rand(1..8) }
    max_storage_parallelism { rand(1..8) }

    trait :backup_id do
      backup_id { '11493107454_2018_04_25_10.6.4-ce' }
    end

    trait :remote_directory do
      remote_directory { %w[daily weekly monthly quarterly upgrade].sample }
    end

    trait :repositories_storages do
      repositories_storages { %w[storage1 storage2] }
    end

    trait :repositories_paths do
      repositories_paths { %w[group-a group-b/project-c] }
    end

    trait :skip_repositories_paths do
      skip_repositories_paths { %w[group-a/project-d group-a/project-e] }
    end

    trait :strategy_copy do
      strategy { Gitlab::Backup::Cli::Strategy::COPY }
    end

    trait :all do
      backup_id
      remote_directory
      repositories_storages
      repositories_paths
      skip_repositories_paths
      strategy_copy
    end
  end
end
