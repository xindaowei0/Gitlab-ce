# frozen_string_literal: true

class EventPresenter < Gitlab::View::Presenter::Delegated
  presents :event

  def resource_parent_name
    if project_id
      project.full_name
    elsif group_id
      group.full_name
    else
      ''
    end
  end

  def target_link
    case resource_parent
    when Group
      [event.group, event.target]
    when Project
      [event.project.namespace.becomes(Namespace), event.project, event.target]
    else
      ''
    end
  end
end
