# frozen_string_literal: true

class BackfillOrphanedNamespaces < Gitlab::Database::Migration[2.2]
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '17.6'

  ORPHANED_NAMESPACES = {
    '59253624' => %w[59248154 59248156 59248157],
    '14391365' => %w[14485469]
  }.freeze

  class Group < MigrationRecord
    self.table_name = 'namespaces'
  end

  def up
    return unless Gitlab.com?

    ORPHANED_NAMESPACES.each do |parent_id, group_ids|
      new_parent_group = Group.find_by(id: parent_id)
      next unless new_parent_group

      groups_to_transfer(group_ids).each do |group|
        transfer_group(group, new_parent_group)
      end
    end
  end

  def down; end

  private

  def groups_to_transfer(group_ids)
    Group.where(id: group_ids)
  end

  def transfer_group(group, parent_group)
    service = ::Groups::TransferService.new(group, admin_bot)

    return unless service.execute(parent_group)

    group.preload_shared_group_links
  end

  def admin_bot
    @_admin_bot ||= Users::Internal.admin_bot
  end
end
