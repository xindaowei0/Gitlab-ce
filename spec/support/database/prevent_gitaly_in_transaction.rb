# frozen_string_literal: true

module Database
  module PreventGitalyInTransaction
    module GitalyClientMixin
      extend ActiveSupport::Concern

      class_methods do
        def call(...)
          Database::PreventGitalyInTransaction.analyze_gitaly_call

          super
        end
      end
    end

    module SpecHelpers
      def with_gitaly_calls_in_transactions_prevented(file_path:)
        Thread.current[:prevent_gitaly_calls_in_transactions] = true
        Thread.current[:prevent_gitaly_calls_in_transactions_file_path] = file_path

        yield

      ensure
        Thread.current[:prevent_gitaly_calls_in_transactions] = false
        Thread.current[:prevent_gitaly_calls_in_transactions_file_path] = nil
      end
    end

    def self.install!
      Gitlab::GitalyClient.prepend(Database::PreventGitalyInTransaction::GitalyClientMixin)
    end

    def self.analyze_gitaly_call
      # Transaction stack includes transactions for all databases, even though it's on ApplicationRecord
      transaction_stack = ApplicationRecord.gitlab_transactions_stack

      return unless transaction_stack.any?

      Thread.current[:has_gitaly_call_in_transaction] = true

      return unless Thread.current[:prevent_gitaly_calls_in_transactions]

      log_gitaly_in_transaction(Thread.current[:prevent_gitaly_calls_in_transactions_file_path])
    end

    def self.log_gitaly_in_transaction(file_path)
      log_file = Rails.root.join("log/gitaly-in-transaction-allowlist.log")

      # If the file exists check if the path is already in the logs
      return if File.exist?(log_file) && File.read(log_file).split("\n").include?(file_path)

      File.open(log_file, 'a') do |f|
        f.puts(file_path)
      end
    end
  end
end

RSpec.configure do |config|
  Database::PreventGitalyInTransaction.install!

  config.include(::Database::PreventGitalyInTransaction::SpecHelpers)
  Thread.current[:prevent_gitaly_calls_in_transactions_file_path] = nil

  config.around do |example|
    with_gitaly_calls_in_transactions_prevented(file_path: example.file_path_rerun_argument) do
      example.run
    end
  end
end
