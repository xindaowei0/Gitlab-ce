# frozen_string_literal: true

class SentNotification < ApplicationRecord
  include SentNotificationsShared

  def self.partitioned_model
    if Feature.enabled?(:use_partitioned_sent_notifications_table, :instance)
      PartitionedSentNotification
    else
      self
    end
  end
end

SentNotification.prepend_mod
