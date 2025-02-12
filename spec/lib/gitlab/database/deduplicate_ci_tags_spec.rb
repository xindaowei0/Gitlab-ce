# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::DeduplicateCiTags, :aggregate_failures, feature_category: :runner do
  let(:logger) { instance_double(Logger) }
  let(:dry_run) { false }
  let(:service) { described_class.new(logger: logger, dry_run: dry_run) }

  let(:connection) { ::Ci::ApplicationRecord.connection }
  let(:partition_id) { 100 }
  let(:project_id) { 1 }
  let(:build_id) { create_build }
  let(:runner_id) { create_runner }
  let(:tag_ids) { connection.select_values("INSERT INTO tags (name) VALUES ('docker'), ('postgres') RETURNING id") }
  let!(:tagging_ids) do
    create_taggings(
      { taggable_type: 'Ci::Runner', taggable_id: runner_id, tag_id: tag_ids.first },
      { taggable_type: 'Ci::Runner', taggable_id: runner_id, tag_id: tag_ids.second },
      { taggable_type: 'Ci::Build', taggable_id: build_id, tag_id: tag_ids.second }
    )
  end

  let!(:ci_build_tagging_ids) do
    connection.select_values(<<~SQL)
      INSERT INTO p_ci_build_tags (tag_id, build_id, partition_id, project_id)
        VALUES (#{tag_ids.first}, #{build_id}, #{partition_id}, #{project_id}),
               (#{tag_ids.second}, #{build_id}, #{partition_id}, #{project_id})
      RETURNING id;
    SQL
  end

  let!(:ci_runner_tagging_ids) do
    connection.select_values(<<~SQL)
      INSERT INTO ci_runner_taggings (tag_id, runner_id, runner_type)
        VALUES (#{tag_ids.first}, #{runner_id}, 1),
               (#{tag_ids.second}, #{runner_id}, 1)
      RETURNING id;
    SQL
  end

  describe '#execute' do
    subject(:execute) { service.execute }

    before do
      allow(logger).to receive(:info)
    end

    it 'does not change number of tags' do
      expect { execute }.to not_change { table_count('tags') }

      expect(logger).to have_received(:info).with('No duplicate tags found in ci database')
    end

    context 'when duplicate tags exist' do
      let(:duplicate_tag_id) { connection.select_value("INSERT INTO tags (name) VALUES ('postgres') RETURNING id") }
      let(:other_runner_id) { create_runner }
      let(:other_build_id) { create_build }
      let(:duplicate_build_tagging_id) do
        create_taggings({ taggable_type: 'Ci::Build', taggable_id: other_build_id, tag_id: duplicate_tag_id }).sole
      end

      let!(:duplicate_ci_build_tagging_id) do
        connection.select_value(<<~SQL)
          INSERT INTO p_ci_build_tags (tag_id, build_id, partition_id, project_id)
            VALUES (#{duplicate_tag_id}, #{other_build_id}, #{partition_id}, #{project_id})
          RETURNING id;
        SQL
      end

      let(:duplicate_runner_tagging_id) do
        create_taggings({ taggable_type: 'Ci::Runner', taggable_id: other_runner_id, tag_id: duplicate_tag_id }).sole
      end

      let(:duplicate_ci_runner_tagging_id) do
        connection.select_value(<<~SQL)
          INSERT INTO ci_runner_taggings (tag_id, runner_id, runner_type)
            VALUES (#{duplicate_tag_id}, #{other_runner_id}, 1) RETURNING id
        SQL
      end

      let(:duplicate_tagging_ids) do
        [
          duplicate_build_tagging_id, duplicate_ci_build_tagging_id, duplicate_runner_tagging_id,
          duplicate_ci_runner_tagging_id
        ]
      end

      around do |example|
        tagging_ids

        connection.transaction do
          # allow a scenario where multiple tags with same name coexist
          connection.execute('DROP INDEX index_tags_on_name')

          duplicate_tagging_ids

          example.run
        end
      end

      it 'deletes duplicate tag and updates taggings' do
        expect { execute }
          .to change { table_count('tags') }.by(-1)
          .and not_change { tagging_relationship_for(tagging_ids.third) }
          .and not_change { tagging_relationship_for(tagging_ids.second) }
          .and not_change { ci_runner_tagging_relationship_for(ci_runner_tagging_ids.second) }
          .and change { tagging_relationship_for(duplicate_build_tagging_id) }
            .from(other_build_id => duplicate_tag_id)
            .to(other_build_id => tag_ids.second)
          .and change { ci_build_tagging_relationship_for(duplicate_ci_build_tagging_id) }
            .from(other_build_id => duplicate_tag_id)
            .to(other_build_id => tag_ids.second)
          .and change { tagging_relationship_for(duplicate_runner_tagging_id) }
            .from(other_runner_id => duplicate_tag_id)
            .to(other_runner_id => tag_ids.second)
          .and change { ci_runner_tagging_relationship_for(duplicate_ci_runner_tagging_id) }
            .from(other_runner_id => duplicate_tag_id)
            .to(other_runner_id => tag_ids.second)

        expect(logger).to have_received(:info).with('Deduplicating 1 tag for ci database')
        expect(logger).to have_received(:info).with('Done')
      end

      context 'and dry_run is true' do
        let(:dry_run) { true }

        it 'does not change number of tags or taggings tag_ids' do
          expect { execute }.to not_change { table_count('tags') }
            .and not_change { tagging_relationship_for(tagging_ids.third) }
            .and not_change { tagging_relationship_for(tagging_ids.second) }
            .and not_change { ci_runner_tagging_relationship_for(ci_runner_tagging_ids.second) }
            .and not_change { tagging_relationship_for(duplicate_build_tagging_id) }
            .and not_change { ci_build_tagging_relationship_for(duplicate_ci_build_tagging_id) }
            .and not_change { tagging_relationship_for(duplicate_runner_tagging_id) }
            .and not_change { ci_runner_tagging_relationship_for(duplicate_ci_runner_tagging_id) }

          expect(logger).to have_received(:info).with('DRY RUN:')
          expect(logger).to have_received(:info).with('Deduplicating 1 tag for ci database')
          expect(logger).to have_received(:info).with('Done')
        end
      end
    end
  end

  private

  def create_runner
    connection.select_value("INSERT INTO ci_runners (runner_type) VALUES (#{project_id}) RETURNING id")
  end

  def create_build
    connection.select_value(<<~SQL)
      INSERT INTO p_ci_builds (partition_id, project_id) VALUES (#{partition_id}, #{project_id}) RETURNING id
    SQL
  end

  def create_taggings(*taggings)
    values = taggings.map { |t| "(#{t[:tag_id]}, #{t[:taggable_id]}, '#{t[:taggable_type]}', 'tags')" }.join(', ')

    connection.select_values(<<~SQL)
      INSERT INTO taggings (tag_id, taggable_id, taggable_type, context)
        VALUES #{values}
        RETURNING id
    SQL
  end

  def table_count(table_name)
    connection.select_value("SELECT COUNT(*) FROM #{table_name}")
  end

  def tagging_relationship_for(tagging_id)
    connection.execute("SELECT taggable_id, tag_id FROM taggings WHERE id = #{tagging_id}").values.to_h
  end

  def ci_build_tagging_relationship_for(tagging_id)
    connection.execute("SELECT build_id, tag_id FROM p_ci_build_tags WHERE id = #{tagging_id}").values.to_h
  end

  def ci_runner_tagging_relationship_for(tagging_id)
    connection.execute("SELECT runner_id, tag_id FROM ci_runner_taggings WHERE id = #{tagging_id}").values.to_h
  end
end
