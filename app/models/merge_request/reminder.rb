# frozen_string_literal: true

class MergeRequest::Reminder < ApplicationRecord # rubocop:disable Style/ClassAndModuleChildren -- following pattern for folder
  belongs_to :user
  belongs_to :project
  belongs_to :merge_request
end
