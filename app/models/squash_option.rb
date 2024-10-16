class SquashOption < ApplicationRecord
  belongs_to :project
  belongs_to :protected_branch

  # TODO
  # Validations
  # Scopes

  enum setting: {
    never: 0,
    always: 1,
    default_on: 2,
    default_off: 3
  }, _prefix: 'squash'

  scope :for_all_protected_branches, -> { where(protected_branch_id: nil) }

  def for_all_protected_branches?
    protected_branch_id.nil?
  end
end
