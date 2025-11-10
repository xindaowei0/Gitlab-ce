# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::RunnerAdmissionController, feature_category: :continuous_integration do
  let_it_be(:admission_controller) { create(:ci_runner_admission_controller) }

  subject { admission_controller.as_json }

  it 'includes basic fields' do
    is_expected.to include(
      'id' => admission_controller.id,
      'description' => admission_controller.description,
      'created_at' => admission_controller.created_at.as_json,
      'updated_at' => admission_controller.updated_at.as_json
    )
  end
end
