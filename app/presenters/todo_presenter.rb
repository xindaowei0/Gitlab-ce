# frozen_string_literal: true

class TodoPresenter < Gitlab::View::Presenter::Delegated
  presents ::Todo, as: :todo

  def self.action_types
    [
      {
        id: 1,
        value: :assigned,
        title: s_('Todos|Assigned'),
        description: 'User was assigned.'
      },
      {
        id: 2,
        value: :mentioned,
        title: s_('Todos|Mentioned'),
        description: 'User was mentioned.'
      },
      {
        id: 3,
        value: :build_failed,
        title: s_('Todos|Build failed'),
        description: 'Build triggered by the user failed.'
      },
      {
        id: 4,
        value: :marked,
        title: s_('Todos|Marked'),
        description: 'User added a to-do item.'
      },
      {
        id: 5,
        value: :approval_required,
        title: s_('Todos|Approval required'),
        description: 'User was set as an approver.'
      },
      {
        id: 6,
        value: :unmergeable,
        title: s_('Todos|Unmergeable'),
        description: 'Merge request authored by the user could not be merged.'
      },
      {
        id: 7,
        value: :directly_addressed,
        title: s_('Todos|Directly addressed'),
        description: 'User was directly addressed.'
      },
      {
        id: 8,
        value: :merge_train_removed,
        title: s_('Todos|Merge train removed'),
        description: 'Merge request authored by the user was removed from the merge train.'
      },
      {
        id: 9,
        value: :review_requested,
        title: s_('Todos|Review requested'),
        description: 'Review was requested from the user.'
      },
      {
        id: 10,
        value: :member_access_requested,
        title: s_('Todos|Member access request'),
        description: 'Group or project access requested from the user.'
      },
      {
        id: 11,
        value: :review_submitted,
        title: s_('Todos|Review submitted'),
        description: 'Merge request authored by the user received a review.'
      },
      {
        id: 12,
        value: :okr_checkin_requested,
        title: s_('Todos|OKR checkin requested'),
        description: 'An OKR assigned to the user requires an update.'
      },
      {
        id: 13,
        value: :added_approver,
        title: s_('Todos|Added approver'),
        description: 'User was added as an approver.'
      },
      {
        id: 14,
        value: :ssh_key_expired,
        title: s_('Todos|SSH key expired'),
        description: 'SSH key of the user has expired.'
      },
      {
        id: 15,
        value: :ssh_key_expiring_soon,
        title: s_('Todos|SSH key expiring soon'),
        description: 'SSH key of the user will expire soon.'
      }
    ]
  end

  def self.target_types
    # TODO: Not sure what `id` is good for.
    [
      {
        id: 'Issue',
        value: 'ISSUE',
        title: s_('Todos|Issue')
      },
      {
        id: 'WorkItem', # Note: This ID has no equivalent in `app/helpers/todos_helper.rb`.
        value: 'WORKITEM',
        title: s_('Todos|Work item')
      },
      {
        id: 'MergeRequest',
        value: 'MERGEREQUEST',
        title: s_('Todos|Merge request')
      },
      {
        id: 'DesignManagement::Design',
        value: 'DESIGN',
        title: s_('Todos|Design')
      },
      {
        id: 'AlertManagement::Alert',
        value: 'ALERT',
        title: s_('Todos|Alert')
      },
      {
        id: 'Epic', # Note: This ID has no equivalent in `app/helpers/todos_helper.rb`.
        value: 'EPIC',
        title: s_('Todos|Epic')
      },
      {
        id: 'Key',
        value: 'KEY',
        title: s_('Todos|SSH key')
      }
    ]
  end
end
