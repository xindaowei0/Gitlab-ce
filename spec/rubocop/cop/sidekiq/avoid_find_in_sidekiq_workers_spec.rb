# frozen_string_literal: true

require 'rubocop_spec_helper'
require_relative '../../../../rubocop/cop/sidekiq/avoid_find_in_sidekiq_workers'

RSpec.describe RuboCop::Cop::Sidekiq::AvoidFindInSidekiqWorkers, feature_category: :shared do
  before do
    allow(cop).to receive(:in_worker?).and_return(true)
  end

  context 'when find is used' do
    it 'adds an offense' do
      expect_offense(<<~CODE)
        class SomeWorker
          include ApplicationWorker

          def perform
            namespace = Namespace.find(namespace_id)
                        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Refrain from using `find`, use `find_by` instead.[...]
          end
        end
      CODE
    end

    context 'when not in a worker' do
      it 'adds no offense' do
        allow(cop).to receive(:in_worker?).and_return(false)

        expect_no_offenses(<<~CODE)
          class SomeWorker
            include ApplicationWorker

            def perform
              namespace = Namespace.find(namespace_id)
            end
          end
        CODE
      end
    end
  end

  context 'when find is not used' do
    it 'adds no offense' do
      expect_no_offenses(<<~CODE)
        class SomeWorker
          include ApplicationWorker

          def perform
            namespace = Namespace.find_by(namespace_id)
            return unless namespace
          end
        end
      CODE
    end
  end
end
