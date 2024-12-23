# frozen_string_literal: true

require 'rubocop_spec_helper'

require_relative '../../../../rubocop/cop/style/private_helper_methods'

RSpec.describe RuboCop::Cop::Style::PrivateHelperMethods, feature_category: :shared do
  it 'registers an offense' do
    expect_offense(<<~RUBY)
      def public_method
      end

      private def inline_private_method
              ^^^^^^^^^^^^^^^^^^^^^^^^^ Private helper methods should begin with an underscore
      end

      private

      def method
      ^^^^^^^^^^ Private helper methods should begin with an underscore
      end
    RUBY
  end

  it 'accepts correctly formatted private method name' do
    expect_no_offenses(<<~RUBY)
      def public_method
      end

      private def _inline_private_method
      end

      private

      def _method
      end
    RUBY
  end

  it 'does not register an offense for public methods' do
    expect_no_offenses(<<~RUBY)
      def public_method
      end

      public

      def explicit_public_method
      end
    RUBY
  end

  it 'does not register an offense for protected methods' do
    expect_no_offenses(<<~RUBY)
      protected

      def protected_method
      end

      def another_protected_method
      end
    RUBY
  end
end
