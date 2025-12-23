# frozen_string_literal: true

module SignInFormVueHelpers
  def with_and_without_sign_in_form_vue(&block)
    context "with sign_in_form_vue feature flag disabled" do
      before do
        stub_feature_flags(sign_in_form_vue: false)
      end

      module_eval(&block)
    end
    
    context "with sign_in_form_vue feature flag enabled", :js do
      module_eval(&block)
    end
  end
end

RSpec.configure do |config|
  config.extend SignInFormVueHelpers, type: :feature
end