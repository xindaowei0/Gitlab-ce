# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GemExtensions::ActiveRecord::ConnectionAdapters::Transaction::TransactionCallbacks, feature_category: :shared do
  describe '.after_commit' do
    let(:collection) { [] }

    context 'with real transaction' do
      subject(:unit_of_work) do
        ApplicationRecord.transaction do
          ApplicationRecord.current_transaction.after_commit do
            collection << :after_commit
          end

          collection << :not_after_commit
        end
      end

      it 'executes the given block after the transaction commits' do
        unit_of_work

        expect(collection).to eq([:not_after_commit, :after_commit])
      end
    end

    context 'with savepoints' do
      subject(:unit_of_work) do
        ApplicationRecord.transaction do
          ApplicationRecord.transaction(requires_new: true) do
            ApplicationRecord.current_transaction.after_commit do
              collection << :after_commit
            end

            collection << :not_after_commit
          end
        end
      end

      it 'executes the given block after the transaction commits' do
        unit_of_work

        expect(collection).to eq([:not_after_commit, :after_commit])
      end
    end
  end
end
