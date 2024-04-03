# frozen_string_literal: true

FactoryBot.define do
  factory :cascading_setting_override do
    project
    namespace { project.root_ancestor }
    key { 'duo_features_enabled' }
    value { true }
  end
end
