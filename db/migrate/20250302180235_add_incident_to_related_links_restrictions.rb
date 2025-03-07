# frozen_string_literal: true

class AddIncidentToRelatedLinksRestrictions < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  class WorkItemType < MigrationRecord
    self.table_name = 'work_item_types'
  end

  class RelatedLinkRestriction < MigrationRecord
    self.table_name = 'work_item_related_link_restrictions'
  end

  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!

  def up
    incident = WorkItemType.find_by_name('Incident')
    issue = WorkItemType.find_by_name('Issue')
    epic = WorkItemType.find_by_name('Epic')
    task = WorkItemType.find_by_name('Task')
    objective = WorkItemType.find_by_name('Objective')
    key_result = WorkItemType.find_by_name('Key Result')

    unless incident && issue && epic && task && objective && key_result
      Gitlab::AppLogger.warn('Required WorkItemType records are missing, not adding RelatedLinkRestrictions.')
      return
    end

    restrictions = [
      { source_type_id: epic.id, target_type_id: incident.id, link_type: 0 },
      { source_type_id: issue.id, target_type_id: incident.id, link_type: 0 },
      { source_type_id: task.id, target_type_id: incident.id, link_type: 0 },
      { source_type_id: objective.id, target_type_id: incident.id, link_type: 0 },
      { source_type_id: key_result.id, target_type_id: incident.id, link_type: 0 },
      { source_type_id: incident.id, target_type_id: incident.id, link_type: 0 },
      { source_type_id: incident.id, target_type_id: issue.id, link_type: 0 },
      { source_type_id: incident.id, target_type_id: task.id, link_type: 0 },
      { source_type_id: incident.id, target_type_id: objective.id, link_type: 0 },
      { source_type_id: incident.id, target_type_id: key_result.id, link_type: 0 },
      { source_type_id: incident.id, target_type_id: epic.id, link_type: 0 },
      { source_type_id: epic.id, target_type_id: incident.id, link_type: 1 },
      { source_type_id: issue.id, target_type_id: incident.id, link_type: 1 },
      { source_type_id: task.id, target_type_id: incident.id, link_type: 1 },
      { source_type_id: objective.id, target_type_id: incident.id, link_type: 1 },
      { source_type_id: key_result.id, target_type_id: incident.id, link_type: 1 },
      { source_type_id: incident.id, target_type_id: incident.id, link_type: 1 },
      { source_type_id: incident.id, target_type_id: epic.id, link_type: 1 },
      { source_type_id: incident.id, target_type_id: issue.id, link_type: 1 },
      { source_type_id: incident.id, target_type_id: task.id, link_type: 1 },
      { source_type_id: incident.id, target_type_id: objective.id, link_type: 1 },
      { source_type_id: incident.id, target_type_id: key_result.id, link_type: 1 }
    ]

    RelatedLinkRestriction.upsert_all(
      restrictions,
      unique_by: :index_work_item_link_restrictions_on_source_link_type_target
    )
  end

  def down
    incident = WorkItemType.find_by_name('Incident')

    return unless incident

    source_restrictions = RelatedLinkRestriction.where(source_type_id: incident.id)
    target_restrictions = RelatedLinkRestriction.where(target_type_id: incident.id)

    source_restrictions.delete_all
    target_restrictions.delete_all
  end
end
