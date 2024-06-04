# frozen_string_literal: true

FactoryBot.define do
  factory :ci_build_source, class: 'Ci::BuildSource' do
    build factory: :ci_build, scheduling_type: :dag
    source { :scan_execution_policy }
  end
end
