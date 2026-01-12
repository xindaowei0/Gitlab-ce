# frozen_string_literal: true

require 'rubocop_spec_helper'
require_relative '../../../../rubocop/cop/gitlab/users_internal_organization'

RSpec.describe RuboCop::Cop::Gitlab::UsersInternalOrganization, feature_category: :cell do
  it 'registers an offense for direct Users::Internal.alert_bot call' do
    expect_offense(<<~RUBY)
      Users::Internal.alert_bot
      ^^^^^^^^^^^^^^^^^^^^^^^^^ Use `Users::Internal.in_organization(organization).alert_bot` instead of calling `Users::Internal.alert_bot` directly.
    RUBY
  end

  it 'registers an offense for direct Users::Internal.support_bot call' do
    expect_offense(<<~RUBY)
      Users::Internal.support_bot
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `Users::Internal.in_organization(organization).support_bot` instead of calling `Users::Internal.support_bot` directly.
    RUBY
  end

  it 'registers an offense for direct Users::Internal.security_bot call' do
    expect_offense(<<~RUBY)
      Users::Internal.security_bot
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `Users::Internal.in_organization(organization).security_bot` instead of calling `Users::Internal.security_bot` directly.
    RUBY
  end

  it 'registers an offense for direct Users::Internal.automation_bot call' do
    expect_offense(<<~RUBY)
      Users::Internal.automation_bot
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `Users::Internal.in_organization(organization).automation_bot` instead of calling `Users::Internal.automation_bot` directly.
    RUBY
  end

  it 'registers an offense for direct Users::Internal.duo_code_review_bot call' do
    expect_offense(<<~RUBY)
      Users::Internal.duo_code_review_bot
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `Users::Internal.in_organization(organization).duo_code_review_bot` instead of calling `Users::Internal.duo_code_review_bot` directly.
    RUBY
  end

  it 'registers an offense for direct Users::Internal.admin_bot call' do
    expect_offense(<<~RUBY)
      Users::Internal.admin_bot
      ^^^^^^^^^^^^^^^^^^^^^^^^^ Use `Users::Internal.in_organization(organization).admin_bot` instead of calling `Users::Internal.admin_bot` directly.
    RUBY
  end

  it 'registers an offense for direct Users::Internal.ghost call' do
    expect_offense(<<~RUBY)
      Users::Internal.ghost
      ^^^^^^^^^^^^^^^^^^^^^ Use `Users::Internal.in_organization(organization).ghost` instead of calling `Users::Internal.ghost` directly.
    RUBY
  end

  it 'does not register an offense for in_organization usage' do
    expect_no_offenses(<<~RUBY)
      Users::Internal.in_organization(organization).alert_bot
    RUBY
  end

  it 'does not register an offense for support_bot_id' do
    expect_no_offenses(<<~RUBY)
      Users::Internal.support_bot_id
    RUBY
  end

  it 'does not register an offense for bot_avatar' do
    expect_no_offenses(<<~RUBY)
      Users::Internal.bot_avatar(image: 'test.png')
    RUBY
  end
end
