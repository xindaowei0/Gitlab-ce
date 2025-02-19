# frozen_string_literal: true

class BackfillTopicsPublicProjectsCount < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  restrict_gitlab_migration gitlab_schema: :gitlab_main_cell

  BATCH_SIZE = 10_000

  def up
    topics = define_batchable_model('topics')

    topics.each_batch(of: BATCH_SIZE) do |batch|
      connection.execute <<~SQL
        UPDATE topics
        SET public_projects_count = public_projects_topic.count
        FROM (
          SELECT project_topics.topic_id, COUNT(*) as count
          FROM project_topics
          JOIN projects ON project_topics.project_id = projects.id
          WHERE projects.visibility_level = 20
            AND project_topics.topic_id IN (#{batch.pluck(:id).join(',')})
          GROUP BY project_topics.topic_id
        ) AS public_projects_topic
        WHERE topics.id = public_projects_topic.topic_id
          AND topics.id IN (#{batch.pluck(:id).join(',')})
      SQL
    end
  end

  def down
    # no-op
  end
end
