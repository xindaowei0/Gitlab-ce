# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'cross-database foreign keys' do
  # While we are building out Cells, we will be moving tables from gitlab_main schema
  # to either gitlab_main_clusterwide schema or gitlab_main_cell schema.
  # During this transition phase, cross database foreign keys need
  # to be temporarily allowed to exist, until we can work on converting these columns to loose foreign keys.
  # The issue corresponding to the loose foreign key conversion
  # should be added as a comment along with the name of the column.
  let!(:allowed_cross_database_foreign_keys) do
    [
      'issues.correct_work_item_type_id',
      'issues.work_item_type_id',
      'protected_tag_create_access_levels.deploy_key_id',
      'work_item_type_user_preferences.work_item_type_id',
      'abuse_report_user_mentions.note_id',
      'targeted_message_dismissals.targeted_message_id',
      'ssh_signatures.key_id',
      'subscription_add_on_purchases.subscription_add_on_id',
      'protected_branch_push_access_levels.deploy_key_id',
      'audit_events_streaming_http_instance_namespace_filters.audit_events_instance_external_audit_event_destination_id',
      'user_details.bot_namespace_id',
      'oauth_device_grants.application_id',
      'namespace_commit_emails.email_id',
      'deploy_tokens.project_id',
      'deploy_tokens.group_id',
      'audit_events_streaming_instance_namespace_filters.external_streaming_destination_id',
      'user_member_roles.member_role_id',
      'targeted_message_namespaces.targeted_message_id',
      'identities.saml_provider_id',
      'gitlab_subscriptions.hosted_plan_id',
      'work_item_type_custom_fields.work_item_type_id',
      'user_preferences.home_organization_id',
      'project_deploy_tokens.deploy_token_id',
      'gpg_signatures.gpg_key_subkey_id',
      'gpg_signatures.gpg_key_id',
      'x509_commit_signatures.x509_certificate_id',
      'group_deploy_tokens.deploy_token_id',
      'security_trainings.provider_id',
      'analytics_language_trend_repository_languages.programming_language_id'
    ]
  end

  def foreign_keys_for(table_name)
    ApplicationRecord.connection.foreign_keys(table_name)
  end

  def is_cross_db?(fk_record)
    tables = [fk_record.from_table, fk_record.to_table]

    table_schemas = Gitlab::Database::GitlabSchema.table_schemas!(tables)

    !Gitlab::Database::GitlabSchema.cross_foreign_key_allowed?(table_schemas, tables)
  end

  it 'onlies have allowed list of cross-database foreign keys', :aggregate_failures do
    all_tables = ApplicationRecord.connection.data_sources

    all_tables.each do |table|
      foreign_keys_for(table).each do |fk|
        if is_cross_db?(fk)
          column = "#{fk.from_table}.#{fk.column}"
          expect(allowed_cross_database_foreign_keys).to include(column), "Found extra cross-database foreign key #{column} referencing #{fk.to_table} with constraint name #{fk.name}. When a foreign key references another database you must use a Loose Foreign Key instead https://docs.gitlab.com/ee/development/database/loose_foreign_keys.html ."
        end
      end
    end
  end

  it 'only allows existing foreign keys to be present in the exempted list', :aggregate_failures do
    allowed_cross_database_foreign_keys.each do |entry|
      table, _ = entry.split('.')

      all_foreign_keys_for_table = foreign_keys_for(table)
      fk_entry = all_foreign_keys_for_table.find { |fk| "#{fk.from_table}.#{fk.column}" == entry }

      expect(fk_entry).to be_present,
        "`#{entry}` is no longer a foreign key. " \
        "You must remove this entry from the `allowed_cross_database_foreign_keys` list."
    end
  end
end
