# frozen_string_literal: true

module Users
  class Notification < ApplicationRecord
    validates :subject, :body, :user, presence: true

    belongs_to :user

    self.table_name = 'user_notifications'
  end
end
