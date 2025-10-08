# frozen_string_literal: true

RSpec.shared_context 'for ConfidentialityWorkItemsTable context' do
  using RSpec::Parameterized::TableSyntax

  include AdminModeHelper

  # rubocop:disable Metrics/AbcSize -- this table is a shared context

  # This table is tests work item confidentiality for work items.
  # Use it with the 'search respects visibility' shared example.
  # It is required on the context to have three named `let` variables named:
  #   - `non_confidential`: one regular work item
  #   - `confidential`: one confidential work item (no assignee)
  #   - `confidential_user_as_assignee`: one confidential work item (no assignee, shared example will set assignee)
  # Note: The `feature_access_level` is tested with the default setting for the project or group visibility level.
  #
  # visibility_level, :feature_access_level, :membership, :admin_mode, :expected_count
  def confidentiality_table_for_work_item_access
    :public   | :enabled  | :admin      | true  | 3
    :public   | :enabled  | :admin      | false | 1 # non-confidential
    :public   | :enabled  | :planner    | nil   | 3
    :public   | :enabled  | :guest      | nil   | 2 # non-confidential, assigned
    :public   | :enabled  | :non_member | nil   | 1 # non-confidential
    :public   | :enabled  | :anonymous  | nil   | 1

    :internal | :enabled  | :admin      | true  | 3
    :internal | :enabled  | :admin      | false | 1 # non-confidential
    :internal | :enabled  | :planner    | nil   | 3
    :internal | :enabled  | :guest      | nil   | 2 # non-confidential, assigned
    :internal | :enabled  | :non_member | nil   | 1 # non-confidential
    :internal | :enabled  | :anonymous  | nil   | 0

    :private  | :private  | :admin      | true  | 3
    :private  | :private  | :admin      | false | 0
    :private  | :private  | :planner    | nil   | 3
    :private  | :private  | :guest      | nil   | 2 # non-confidential, assigned
    :private  | :private  | :non_member | nil   | 0
    :private  | :private  | :anonymous  | nil   | 0
  end
  # rubocop:enable Metrics/AbcSize
end
