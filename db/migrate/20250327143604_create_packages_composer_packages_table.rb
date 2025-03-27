# frozen_string_literal: true

class CreatePackagesComposerPackagesTable < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  TABLE_NAME = :packages_composer_packages_tables

  def up
    with_lock_retries do
      execute <<-SQL
        CREATE TABLE IF NOT EXISTS #{TABLE_NAME} (
          id bigint NOT NULL DEFAULT nextval('packages_packages_id_seq') PRIMARY KEY,
          project_id bigint NOT NULL,
          created_at timestamp with time zone NOT NULL,
          updated_at timestamp with time zone NOT NULL,
          name character varying NOT NULL,
          version character varying,
          creator_id bigint,
          status smallint DEFAULT 0 NOT NULL,
          last_downloaded_at timestamp with time zone,
          status_message text
        );
      SQL
    end

    constraint = check_constraint_name(TABLE_NAME.to_s, 'status_message', 'max_length')
    add_check_constraint(TABLE_NAME, 'char_length(status_message) <= 255', constraint)

    add_concurrent_index TABLE_NAME,
      %i[project_id id],
      name: :idx_pkgs_composer_pkgs_on_project_id_id

    add_concurrent_index TABLE_NAME,
      %i[project_id name version],
      name: :idx_pkgs_composer_pkgs_on_project_id_name_version

    add_concurrent_index TABLE_NAME,
      %i[creator_id],
      name: :idx_pkgs_composer_pkgs_on_creator_id

    add_concurrent_index TABLE_NAME,
      %i[id created_at],
      name: :idx_pkgs_composer_pkgs_on_id_and_created_at

    add_concurrent_index TABLE_NAME,
      %i[name id],
      name: :idx_pkgs_composer_pkgs_on_name_and_id

    add_concurrent_index TABLE_NAME,
      %i[name],
      using: :gin,
      opclass: :gin_trgm_ops,
      name: :idx_pkgs_composer_pkgs_on_name_trigram

    add_concurrent_index TABLE_NAME,
      %i[project_id created_at],
      name: :idx_pkgs_composer_pkgs_on_project_id_and_created_at

    add_concurrent_index TABLE_NAME,
      %i[project_id status id],
      name: :idx_pkgs_composer_pkgs_on_project_id_and_status_and_id

    add_concurrent_index TABLE_NAME,
      %i[project_id version],
      name: :idx_pkgs_composer_pkgs_on_project_id_and_version
  end

  def down
    drop_table TABLE_NAME
  end
end
