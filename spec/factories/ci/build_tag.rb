# frozen_string_literal: true

FactoryBot.define do
  factory :ci_build_tag, class: 'Ci::BuildTag' do
    build factory: :ci_build, scheduling_type: :dag
    tag_id { 1 }
    project_id { build.project_id }
  end
end
