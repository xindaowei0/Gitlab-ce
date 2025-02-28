# frozen_string_literal: true

require 'rubocop_spec_helper'
require_relative '../../../../rubocop/cop/gitlab/policy_condition_scope'

RSpec.describe RuboCop::Cop::Gitlab::PolicyConditionScope, feature_category: :permissions do
  it 'flags condition with scope: :subject that uses @user' do
    expect_offense(<<~RUBY)
      class SomePolicy < BasePolicy
        condition(:can_manage_provisioned_group?, scope: :subject) do
                                                  ^^^^^^^^^^^^^^^ Condition uses both @user and @subject but specifies a scope.
          @subject.provisioned_by_group&.owned_by?(@user)
        end
      end
    RUBY
  end

  it 'ignores condition with no scope' do
    expect_no_offenses(<<~RUBY)
      class SomePolicy < BasePolicy
        condition(:can_manage_provisioned_group?) do
          @subject.provisioned_by_group&.owned_by?(@user)
        end
      end
    RUBY
  end
end
