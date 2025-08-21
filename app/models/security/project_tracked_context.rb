# frozen_string_literal: true

module Security
  class ProjectTrackedContext < ::SecApplicationRecord
    self.table_name = 'security_project_tracked_contexts'

    belongs_to :project, inverse_of: :security_project_tracked_contexts

    validates :context_name, presence: true, length: { maximum: 256 }
    validates :context_type, presence: true
    validates :context_name, uniqueness: { scope: [:project_id, :context_type] }
    validate :tracked_refs_limit
    validate :default_ref_cannot_be_untracked, if: :is_default?

    enum :context_type, {
      branch: 1,
      tag: 2
    }

    scope :tracked, -> { where(tracked: true) }
    scope :for_project, ->(project_id) { where(project_id: project_id) }
    scope :default_refs, -> { where(is_default: true) }

    # Maximum number of tracked refs per project (default branch + 15 additional refs)
    MAX_TRACKED_REFS_PER_PROJECT = 16

    private

    def tracked_refs_limit
      return unless tracked?

      tracked_query = self.class.where(project_id: project_id, tracked: true)
      tracked_query = tracked_query.where.not(id: id) if persisted?

      return unless tracked_query.limit(MAX_TRACKED_REFS_PER_PROJECT).count >= MAX_TRACKED_REFS_PER_PROJECT

      errors.add(:tracked, "cannot exceed #{MAX_TRACKED_REFS_PER_PROJECT} tracked refs per project")
    end

    def default_ref_cannot_be_untracked
      return unless is_default? && !tracked?

      errors.add(:tracked, 'default ref must be tracked')
    end
  end
end
