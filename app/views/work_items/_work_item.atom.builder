# frozen_string_literal: true

xml.entry do
  work_item_url = if work_item.project.present?
                    project_work_item_url(work_item.project, work_item)
                  else
                    group_work_item_url(work_item.namespace, work_item)
                  end

  xml.id      work_item_url
  xml.link    href: work_item_url
  # using the shovel operator (xml <<) would make us lose indentation, so we do this (https://github.com/rails/rails/issues/7036)
  render(partial: 'work_items/work_item_detail', object: work_item, locals: { builder: xml })
  xml.due_date work_item.due_date if work_item.due_date
end
