# frozen_string_literal: true

require 'rubocop_spec_helper'
require_relative '../../../../rubocop/cop/scalability/concurrency_limit'

RSpec.describe RuboCop::Cop::Scalability::ConcurrencyLimit, feature_category: :global_search do
  subject(:cop) { described_class.new }

  let(:message) { 'Workers should set `concurrency_limit` to prevent incidents. Please refer to https://docs.gitlab.com/ee/development/sidekiq/#concurrency-limit' }

  before do
    allow(cop)
      .to receive(:in_worker?)
      .and_return(true)
  end

  context 'when a worker does not have a concurrency limit' do
    it 'adds an offense' do
      expect_offense(<<~CODE)
        class NoLimitWorker
        ^^^^^^^^^^^^^^^^^^^ Scalability/ConcurrencyLimit: #{message}

        include Sidekiq::Worker

        def perform
        end
        end
      CODE
    end
  end

  context 'when a worker has a concurrency limit' do
    it 'does not add an offense' do
      expect_no_offenses(<<~CODE)
        class LimitedWorker
          include Sidekiq::Worker

          concurrency_limit -> { 10 }

          def perform
          end
        end
      CODE
    end
  end

  context 'when a worker includes a permitted module' do
    it 'does not add an offense' do
      expect_no_offenses(<<~CODE)
        class WorkerWithPermittedModule
          include Sidekiq::Worker
          include Search::Worker

          def perform
          end
        end
      CODE
    end
  end

  context 'when a worker has a concurrency limit and includes a permitted module' do
    it 'does not add an offense' do
      expect_no_offenses(<<~CODE)
        class WorkerWithConcurrencyLimitAndPermittedModule
          include Sidekiq::Worker
          include Search::Worker

          concurrency_limit -> { 5 }

          def perform
          end
        end
      CODE
    end
  end
end
