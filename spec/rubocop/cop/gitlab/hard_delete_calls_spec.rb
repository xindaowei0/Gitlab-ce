# frozen_string_literal: true

require 'rubocop_spec_helper'

require_relative '../../../../rubocop/cop/gitlab/hard_delete_calls'

RSpec.describe RuboCop::Cop::Gitlab::HardDeleteCalls, feature_category: :incident_management do
  it 'registers an offense when using Projects::DestroyService' do
    expect_offense(<<~RUBY)
      Projects::DestroyService.new(project, user).execute
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid direct calls to hard delete classes to reduce risk of data loss.
    RUBY
  end

  it 'registers an offense when using Projects::DestroyWorker' do
    expect_offense(<<~RUBY)
      ProjectDestroyWorker.perform_async(project.id, current_user.id, params)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid direct calls to hard delete classes to reduce risk of data loss.
    RUBY
  end

  it 'registers an offense when using Groups::DestroyService' do
    expect_offense(<<~RUBY)
      Groups::DestroyService.new(group, user).execute
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid direct calls to hard delete classes to reduce risk of data loss.
    RUBY
  end

  it 'registers an offense when using GroupDestroyWorker' do
    expect_offense(<<~RUBY)
      GroupDestroyWorker.perform_async(group.id, user.id)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid direct calls to hard delete classes to reduce risk of data loss.
    RUBY
  end
end
