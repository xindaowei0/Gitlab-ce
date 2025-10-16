# frozen_string_literal: true

ActiveRecord::ConnectionAdapters::Transaction
  .prepend(Cells::TransactionRecord::TransactionExtension)
