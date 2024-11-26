# frozen_string_literal: true

FactoryBot.define do
  factory :lfs_objects_project do
    lfs_object
    project
    repository_type { :project }

    trait :for_project_repo do
      repository_type { :project }
    end

    trait :for_wiki_repo do
      repository_type { :wiki }
    end

    trait :for_design_repo do
      repository_type { :design }
    end

    trait :null_repository_type do
      repository_type { nil }
    end
  end
end
