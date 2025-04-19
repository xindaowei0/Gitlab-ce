# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddCodeCompletionCacheEnabledCascadingSetting < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::MigrationHelpers::CascadingNamespaceSettings
  enable_lock_retries!

  milestone '16.10'

  def up
    add_cascading_namespace_setting :code_completion_cache_enabled, :boolean, default: true, null: false
  end

  def down
    remove_cascading_namespace_setting :code_completion_cache_enabled
  end
end
# frozen_string_literal: true
