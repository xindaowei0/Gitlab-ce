# frozen_string_literal: true

#
# rubocop:disable Gitlab/BoundedContexts -- existing top-level namespace
# rubocop:disable Gitlab/NamespacedClass -- existing namespaced class
class GroupDeletionSchedule < ApplicationRecord
  belongs_to :group
  belongs_to :deleting_user, foreign_key: 'user_id', class_name: 'User', inverse_of: :group_deletion_schedule

  validates :marked_for_deletion_on, presence: true
end
# rubocop:enable Gitlab/NamespacedClass
# rubocop:enable Gitlab/BoundedContexts

GroupDeletionSchedule.prepend_mod
