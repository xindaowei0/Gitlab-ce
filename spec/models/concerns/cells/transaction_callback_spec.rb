# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Cells::TransactionCallback, feature_category: :cell do
  let(:adapter_class) do
    Class.new do
      prepend Cells::TransactionCallback

      attr_reader :transaction_state

      def initialize
        @transaction_state = []
      end

      def begin_isolated_db_transaction(...)
        @transaction_state << :isolated_begin
      end

      def begin_db_transaction
        @transaction_state << :begin
      end

      def commit_db_transaction
        @transaction_state << :commit
      end

      def rollback_db_transaction
        @transaction_state << :rollback
      end
    end
  end

  let(:connection) { adapter_class.new }

  around do |example|
    original_value = Thread.current.thread_variable_get(described_class::THREAD_VARIABLE_NAME)
    Thread.current.thread_variable_set(described_class::THREAD_VARIABLE_NAME, nil)
    example.run
  ensure
    Thread.current.thread_variable_set(described_class::THREAD_VARIABLE_NAME, original_value)
  end

  describe 'thread-local visited stack' do
    it 'initializes empty stack per thread' do
      expect(described_class.visited).to be_nil
      expect(described_class.visited_stack).to eq([])
    end

    it 'returns first element as visited' do
      described_class.visited_stack << { first: 'data' }
      described_class.visited_stack << { second: 'data' }

      expect(described_class.visited).to eq({ first: 'data' })
    end

    it 'maintains separate stacks per thread' do
      described_class.visited_stack << { main: 'thread' }

      other_thread_value = Thread.new do
        described_class.visited_stack << { other: 'thread' }
        described_class.visited
      end.value

      expect(described_class.visited).to eq({ main: 'thread' })
      expect(other_thread_value).to eq({ other: 'thread' })
    end
  end

  describe 'transaction lifecycle' do
    describe '#begin_db_transaction' do
      it 'pushes empty hash to stack' do
        connection.begin_db_transaction

        expect(described_class.visited_stack).to eq([{}])
        expect(connection.transaction_state).to include(:begin)
      end

      it 'handles nested transactions' do
        connection.begin_db_transaction
        connection.begin_db_transaction

        expect(described_class.visited_stack.size).to eq(2)
        expect(described_class.visited_stack).to eq([{}, {}])
      end
    end

    describe '#begin_isolated_db_transaction' do
      it 'pushes empty hash to stack' do
        connection.begin_isolated_db_transaction

        expect(described_class.visited_stack).to eq([{}])
        expect(connection.transaction_state).to include(:isolated_begin)
      end
    end

    describe '#commit_db_transaction' do
      before do
        connection.begin_db_transaction
        described_class.visited_stack.last[['users', 1]] = { 'email' => %w[old new] }
      end

      it 'claims and commits with visited data' do
        expect(Cells::Unique).to receive(:claim_and_commit)
          .with({ ['users', 1] => { 'email' => %w[old new] } })
          .and_yield

        connection.commit_db_transaction

        expect(described_class.visited_stack).to be_empty
        expect(connection.transaction_state).to include(:commit)
      end

      it 'maintains stack if commit fails' do
        connection.begin_db_transaction
        described_class.visited_stack.last[['users', 1]] = { 'email' => %w[old new] }

        expect(Cells::Unique).to receive(:claim_and_commit).and_yield

        allow(connection).to receive(:commit_db_transaction).and_wrap_original do |original_method, *args|
          original_method.call(*args)
          raise ActiveRecord::StatementInvalid, 'Connection lost'
        end

        expect do
          connection.commit_db_transaction
        end.to raise_error(ActiveRecord::StatementInvalid)

        expect(described_class.visited_stack.size).to eq(1)
      end

      it 'handles empty visited data' do
        described_class.visited_stack.last.clear

        expect(Cells::Unique).to receive(:claim_and_commit).with({}).and_yield

        connection.commit_db_transaction
        expect(described_class.visited_stack).to be_empty
      end
    end

    describe '#rollback_db_transaction' do
      context 'with balanced transaction' do
        before do
          connection.begin_db_transaction
        end

        it 'rolls back and pops stack' do
          expect(Cells::Unique).to receive(:rollback).and_yield

          result = connection.rollback_db_transaction

          expect(result).to be true
          expect(described_class.visited_stack).to be_empty
          expect(connection.transaction_state).to include(:rollback)
        end
      end

      context 'with unbalanced rollback' do
        it 'handles rollback without corresponding begin' do
          expect(Cells::Unique).to receive(:rollback).and_yield

          result = connection.rollback_db_transaction

          expect(result).to be false
          expect(described_class.visited_stack).to be_empty
          expect(connection.transaction_state).to include(:rollback)
        end
      end

      context 'with nested transactions' do
        before do
          connection.begin_db_transaction
          connection.begin_db_transaction
          described_class.visited_stack[0][['users', 1]] = 'outer'
          described_class.visited_stack[1][['users', 2]] = 'inner'
        end

        it 'only rolls back innermost transaction' do
          expect(described_class.visited_stack.size).to eq(2)
          expect(Cells::Unique).to receive(:rollback).and_yield

          connection.rollback_db_transaction

          expect(described_class.visited_stack.size).to eq(1)
          expect(described_class.visited_stack.first).to eq({ ['users', 1] => 'outer' })
        end
      end
    end
  end

  describe 'integration scenarios' do
    it 'handles successful transaction flow' do
      connection.begin_db_transaction

      described_class.visited[['users', 1]] = { 'name' => %w[old new] }

      expect(Cells::Unique).to receive(:claim_and_commit)
        .with({ ['users', 1] => { 'name' => %w[old new] } })
        .and_yield

      connection.commit_db_transaction

      expect(described_class.visited_stack).to be_empty
    end

    it 'handles rollback after partial work' do
      connection.begin_db_transaction

      described_class.visited[['users', 1]] = { 'name' => %w[old new] }

      expect(Cells::Unique).to receive(:rollback).and_yield

      connection.rollback_db_transaction

      expect(described_class.visited_stack).to be_empty
    end

    it 'handles nested transaction with inner rollback' do
      connection.begin_db_transaction
      described_class.visited[['outer', 1]] = 'data'

      connection.begin_isolated_db_transaction
      described_class.visited_stack.last[['inner', 1]] = 'data'

      expect(Cells::Unique).to receive(:rollback).and_yield
      connection.rollback_db_transaction

      expect(Cells::Unique).to receive(:claim_and_commit)
        .with({ ['outer', 1] => 'data' })
        .and_yield

      connection.commit_db_transaction

      expect(described_class.visited_stack).to be_empty
    end
  end

  describe 'error handling' do
    it 'maintains consistency when claim service fails' do
      connection.begin_db_transaction
      described_class.visited[['users', 1]] = 'data'

      expect(Cells::Unique).to receive(:claim_and_commit)
        .and_raise(StandardError, 'Claim service unavailable')

      expect { connection.commit_db_transaction }
        .to raise_error(StandardError, 'Claim service unavailable')

      expect(described_class.visited_stack.size).to eq(1)
    end
  end
end
