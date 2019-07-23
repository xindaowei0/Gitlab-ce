class BoardListsSetting < ApplicationRecord
  belongs_to :user
  belongs_to :list

  validates :user_id, uniqueness: { scope: :list_id, message: "Should have one list setting per user" }
end
