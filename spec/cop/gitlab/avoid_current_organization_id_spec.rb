# frozen_string_literal: true

require 'rubocop_spec_helper'
require 'rubocop/rspec/support' # Ensure RuboCop RSpec helpers are available

# Adjust the path if your cop is in a different location relative to the spec file.
require_relative '../../../rubocop/cop/gitlab/avoid_current_organization_id'

RSpec.describe RuboCop::Cop::Gitlab::AvoidCurrentOrganizationId, feature_category: :organization do
  include RuboCop::RSpec::ExpectOffense # Provides `expect_offense`, `expect_no_offenses`

  # `subject(:cop)` is a standard way to refer to an instance of the described class in RSpec.
  subject(:cop) { described_class.new }

  # The base message defined in the cop.
  let(:cop_message) { described_class::MSG }
  # The full message expected in offenses, including the cop name prefix.
  let(:expected_message) { "#{described_class.cop_name}: #{cop_message}" }

  context 'when `Current.organization&.id` is used' do
    it 'registers an offense for `Current.organization&.id`' do
      expect_offense(<<~RUBY)
        id = Current.organization&.id
             ^^^^^^^^^^^^^^^^^^^^^^^^ #{expected_message}
      RUBY
    end

    it 'registers an offense for `::Current.organization&.id` (top-level constant)' do
      expect_offense(<<~RUBY)
        id = ::Current.organization&.id
             ^^^^^^^^^^^^^^^^^^^^^^^^^^ #{expected_message}
      RUBY
    end

    it 'registers an offense when used in a condition' do
      expect_offense(<<~RUBY)
        if Current.organization&.id == 5
           ^^^^^^^^^^^^^^^^^^^^^^^^ #{expected_message}
        end
      RUBY
    end
  end

  context 'when related but non-offending patterns are used' do
    it 'does not register an offense for `Current.organization.id` (no safe navigation)' do
      expect_no_offenses(<<~RUBY)
        id = Current.organization.id
      RUBY
    end

    it 'does not register an offense for `other_object.organization&.id`' do
      expect_no_offenses(<<~RUBY)
        id = other_object.organization&.id
      RUBY
    end

    it 'does not register an offense for `Current.other_method&.id`' do
      expect_no_offenses(<<~RUBY)
        id = Current.other_method&.id
      RUBY
    end

    it 'does not register an offense for `Current.organization&.other_attribute`' do
      expect_no_offenses(<<~RUBY)
        id = Current.organization&.other_attribute
      RUBY
    end

    it 'does not register an offense for just `Current.organization`' do
      expect_no_offenses(<<~RUBY)
        org = Current.organization
      RUBY
    end

    it 'does not register an offense for a different safe navigation chain' do
      expect_no_offenses(<<~RUBY)
        name = Current.user&.name
      RUBY
    end
  end
end
