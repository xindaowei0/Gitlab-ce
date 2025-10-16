# frozen_string_literal: true

module Cells
  # This class is a fake ActiveRecord::Base which implements the interface
  # partially so that it can be used with
  # ActiveRecord::ConnectionAdapters::Transaction#add_record
  # https://github.com/rails/rails/blob/v7.1.5.2/activerecord/lib/active_record/connection_adapters/abstract/transaction.rb#L147-L155
  # From there, several methods are required to be implemented:
  # * #before_committed!
  #   * Implemented by ActiveRecord::Transactions
  # * #committed!
  #   * Implemented by ActiveRecord::Transactions
  # * #rolledback!
  #   * Implemented by ActiveRecord::Transactions
  # * #trigger_transactional_callbacks?
  #   * Implemented by ActiveRecord::Transactions
  #   * Overridden by Cells::TransactionRecord to avoid more interfaces needed
  # * .run_commit_callbacks_on_first_saved_instances_in_transaction
  #   * Normally implemented by ActiveRecord::Core but we implement in Cells::TransactionRecord
  # * #destroyed?
  #   * Normally implemented by ActiveRecord::Persistence but we ignore it
  # * #_new_record_before_last_commit
  #   * Implemented by ActiveRecord::Transactions
  # We ignore some methods because they won't be called under specific
  # conditions, specifically when the following both return true:
  # * .run_commit_callbacks_on_first_saved_instances_in_transaction
  # * #trigger_transactional_callbacks?
  class TransactionRecord
    module TransactionExtension
      attr_accessor :cells_current_transaction_record
    end

    include ActiveSupport::Callbacks
    include ActiveRecord::Transactions

    # Ensure we call callbacks only once. See:
    # ActiveRecord::ConnectionAdapters::Transaction#
    #   prepare_instances_to_run_callbacks_on
    # https://github.com/rails/rails/blob/v7.1.5.2/activerecord/lib/active_record/connection_adapters/abstract/transaction.rb#L273
    def self.run_commit_callbacks_on_first_saved_instances_in_transaction
      true
    end

    # TODO: hack to assign to current transaction
    # Figure out a better way to do this
    # Current? but what if nested transactions?
    # what is the transactions gets rolled back?
    def self.current_transaction(connection)
      return unless Current.cells_claims_leases?

      # The Cells::OutstandingLease requires a transaction to be open
      # to ensure that the lease is only created if the transaction
      # within a transaction and not outside of one
      if connection.current_transaction.closed? # rubocop:disable Style/IfUnlessModifier -- this is more clear
        raise 'The Cells::TransactionRecord requires transaction to be open'
      end

      current_transaction = connection.current_transaction

      instance = current_transaction.cells_current_transaction_record
      return instance if instance

      TransactionRecord.new(connection, current_transaction).tap do |instance|
        current_transaction.cells_current_transaction_record = instance
        current_transaction.add_record(instance, true) # Ensure no WeakMap
      end
    end

    def initialize(connection, transaction)
      @connection = connection
      @transaction = transaction
      @create_records = []
      @destroy_records = []
      @outstanding_lease = nil
      @done = false
    end

    def create_record(metadata)
      raise 'Lease already created' if @outstanding_lease

      @create_records << metadata
      pp("create_record #{object_id} #{metadata}")
    end

    def destroy_record(metadata)
      raise 'Lease already created' if @outstanding_lease

      @destroy_records << metadata
      pp("destroy_record #{object_id} #{metadata}")
    end

    # Always trigger callbacks. See:
    # ActiveRecord::ConnectionAdapters::Transaction#
    #   prepare_instances_to_run_callbacks_on
    # https://github.com/rails/rails/blob/v7.1.5.2/activerecord/lib/active_record/connection_adapters/abstract/transaction.rb#L269
    def trigger_transactional_callbacks?
      true
    end

    before_commit do
      raise 'Already done' if @done
      raise 'Already created lease' if @outstanding_lease
      raise 'Cross-database lease' if Cells::OutstandingLease.connection != @connection

      @outstanding_lease = Cells::OutstandingLease.create_from_request!(
        create_records: @create_records,
        destroy_records: @destroy_records
      )
    end

    after_rollback do
      raise 'Already done' if @done

      # It is possible that lease might be not created yet,
      # since the transaction might be rolledback prematurely
      next unless @outstanding_lease

      @outstanding_lease.send_rollback_update!
      @outstanding_lease.destroy! # the lease is no longer needed
      @done = true
    end

    after_commit do
      raise 'Already done' if @done
      raise 'No lease created' unless @outstanding_lease

      @outstanding_lease.send_commit_update!
      @outstanding_lease.destroy! # the lease is no longer needed
      @done = true
    end
  end
end
