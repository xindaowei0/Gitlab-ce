# frozen_string_literal: true

module Users
  class BroadcastMessageDismissal < MainClusterwide::ApplicationRecord
    belongs_to :user
    belongs_to :broadcast_message, class_name: 'System::BroadcastMessage'

    validates :user, presence: true
    validates :broadcast_message, presence: true

    self.table_name = 'user_broadcast_message_dismissals'
  end
end
