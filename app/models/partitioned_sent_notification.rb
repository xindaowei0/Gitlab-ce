# frozen_string_literal: true

class PartitionedSentNotification < ApplicationRecord # rubocop:disable Gitlab/NamespacedClass,Gitlab/BoundedContexts -- Temp model to partition table
  extend SuppressCompositePrimaryKeyWarning
  include PartitionedTable

  self.table_name = :sent_notifications_7abbf02cb6
  self.primary_key = :id

  partitioned_by :created_at, strategy: :monthly, retain_for: 1.year

  # Add every change in SentNotificationsShared as two models should currently share the same logic
  # while we partition the table.
  include SentNotificationsShared
end
