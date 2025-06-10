# frozen_string_literal: true

require 'rubocop_spec_helper'
require_relative '../../../../rubocop/cop/sidekiq/hash_argument'

RSpec.describe RuboCop::Cop::Sidekiq::HashArgument, feature_category: :shared do
  it 'adds an offense when worker does not accept parameter hash' do
    expect_offense(<<~RUBY)
        class SomeWorker
          include ApplicationWorker

          def perform(id)
              ^^^^^^^ Method must have at least one hash argument (params = {}). See https://docs.gitlab.com/development/sidekiq/compatibility_across_updates/#parameter-hash-argument
          end
        end
    RUBY
  end

  it 'adds no offense when worker accepts a parameter hash' do
    expect_no_offenses(<<~RUBY)
        class SomeWorker
          include ApplicationWorker

          def perform(id, options = {})
          end
        end
    RUBY
  end

  it 'adds no offense when worker accepts single splat arg' do
    expect_no_offenses(<<~RUBY)
        class SomeWorker
          include ApplicationWorker

          def perform(id, *args)
          end
        end
    RUBY
  end

  it 'adds no offense when worker accepts double splat arg' do
    expect_no_offenses(<<~RUBY)
        class SomeWorker
          include ApplicationWorker

          def perform(id, **kwargs)
          end
        end
    RUBY
  end

  it 'adds no offense when worker has arguments forwarding' do
    expect_no_offenses(<<~RUBY)
        class SomeWorker
          include ApplicationWorker

          def perform(...)
          end
        end
    RUBY
  end

  it 'adds no offense when worker accepts argument named `params`' do
    expect_no_offenses(<<~RUBY)
        class SomeWorker
          include ApplicationWorker

          def perform(params)
          end
        end
    RUBY
  end
end
