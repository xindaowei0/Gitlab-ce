# frozen_string_literal: true

class Board < ApplicationRecord
  belongs_to :group
  belongs_to :project

  has_many :lists, -> { order(:list_type, :position) }, dependent: :delete_all # rubocop:disable Cop/ActiveRecordDependent

  validates :project, presence: true, if: :project_needed?
  validates :group, presence: true, unless: :project

  def project_needed?
    !group
  end

  def parent
    @parent ||= group || project
  end

  def group_board?
    group_id.present?
  end

  def project_board?
    project_id.present?
  end

  def backlog_list
    lists.merge(List.backlog).take
  end

  def closed_list
    lists.merge(List.closed).take
  end

  # Maybe we could always return true here
  # and just filter the projects that user is reporter on
  # the dropdown. Will let Frontend decide.
  def can_add_issues?(user)
    projects = project_board? ? Array(parent) : parent.projects

    projects.any? do |project|
      # This will generate one query for each project,
      # but it is safer than just checking if user a is reporter.
      # Not sure which one to use yet.
      Ability.allowed?(user, :admin_issue, project)
    end
  end

  def scoped?
    false
  end
end
