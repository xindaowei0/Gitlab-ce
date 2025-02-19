# frozen_string_literal: true

require 'rubocop_spec_helper'
require_relative '../../../../rubocop/cop/gitlab/permission_name'

RSpec.describe RuboCop::Cop::Gitlab::PermissionName, feature_category: :system_access do
  it 'registers an offense for permissions with non-approved verbs' do
    expect_offense(<<~RUBY)
      class ProjectPolicy < BasePolicy
        rule { guest }.policy do
          enable :access_project
                 ^^^^^^^^^^^^^^^ Permission names should follow the pattern: verb-feature(-subfeature) using approved verbs
        end
      end
    RUBY
  end

  it 'does not register an offense for permissions with approved verbs' do
    expect_no_offenses(<<~RUBY)
      class ProjectPolicy < BasePolicy
        rule { guest }.policy do
          enable :read_project
          enable :create_issue
          enable :update_merge_request
          enable :delete_pipeline
          enable :push_code
          enable :download_artifact
        end
      end
    RUBY
  end
end
