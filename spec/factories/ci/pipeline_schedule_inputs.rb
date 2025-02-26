# frozen_string_literal: true

FactoryBot.define do
  factory :ci_pipeline_schedule_input, class: 'Ci::PipelineScheduleInput' do
    sequence(:key) { |n| "input_#{n}" }
    value { 'value' }

    pipeline_schedule factory: :ci_pipeline_schedule
  end
end
