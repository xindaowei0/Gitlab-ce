# frozen_string_literal: true

class AddTriggerForEpicUserMentions < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  def up
    execute <<-SQL
      CREATE OR REPLACE FUNCTION create_issue_user_mention()
      RETURNS TRIGGER AS $$
      DECLARE
        epic_issue_id integer;
      BEGIN
        SELECT issue_id INTO epic_issue_id FROM epics WHERE id = NEW.epic_id;

        IF NOT EXISTS (
          SELECT 1
          FROM issue_user_mentions
          WHERE note_id = NEW.note_id AND issue_id = epic_issue_id
        ) THEN
          INSERT INTO issue_user_mentions (
            issue_id,
            mentioned_users_ids,
            mentioned_projects_ids,
            mentioned_groups_ids,
            note_id,
            group_id
          )
          VALUES (
            epic_issue_id,
            NEW.mentioned_users_ids,
            NEW.mentioned_projects_ids,
            NEW.mentioned_groups_ids,
            NEW.note_id,
            NEW.group_id
          );
        END IF;
        RETURN NEW;
      END;
      $$ LANGUAGE plpgsql;

      CREATE TRIGGER before_insert_epic_user_mention
      BEFORE INSERT ON epic_user_mentions
      FOR EACH ROW
      EXECUTE FUNCTION create_issue_user_mention();
    SQL
  end

  def down
    execute <<-SQL
      DROP TRIGGER IF EXISTS before_insert_epic_user_mention ON epic_user_mentions;
      DROP FUNCTION IF EXISTS create_issue_user_mention;
    SQL
  end
end
