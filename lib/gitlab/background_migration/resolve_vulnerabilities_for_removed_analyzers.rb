# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class ResolveVulnerabilitiesForRemovedAnalyzers < BatchedMigrationJob
      operation_name :resolve_vulnerabilities_for_removed_analyzers
      feature_category :static_application_security_testing

      scope_to ->(relation) { relation.where(state: 1, archived: false) }

      # rubocop:disable Gitlab/DocUrl -- help_page_url is only for docs under the /help path
      RESOLVED_VULNERABILITY_COMMENT =
        'This vulnerability was automatically resolved because it was created by an analyzer that has ' \
          'been removed from GitLab SAST. For details about this change, see ' \
          'https://docs.gitlab.com/ee/update/deprecations.html#sast-analyzer-coverage-changing-in-gitlab-170.'
      # rubocop:enable Gitlab/DocUrl

      REMOVED_SCANNERS = %w[
        eslint
        gosec
        bandit
        security_code_scan
        brakeman
        flawfinder
        mobsf
        njsscan
        nodejs-scan
        nodejs_scan
        phpcs_security_audit
      ].index_with { true }

      module Migratable
        module Enums
          module Vulnerability
            VULNERABILITY_STATES = {
              detected: 1,
              confirmed: 4,
              resolved: 3,
              dismissed: 2
            }.with_indifferent_access.freeze

            SEVERITY_LEVELS = {
              info: 1,
              unknown: 2,
              low: 4,
              medium: 5,
              high: 6,
              critical: 7
            }.with_indifferent_access.freeze

            def self.severity_levels
              SEVERITY_LEVELS
            end

            def self.vulnerability_states
              VULNERABILITY_STATES
            end
          end
        end

        module Vulnerabilities
          class Read < ApplicationRecord
            self.table_name = "vulnerability_reads"

            enum severity: Migratable::Enums::Vulnerability.severity_levels, _prefix: :severity
          end

          class Statistic < ApplicationRecord
            self.table_name = 'vulnerability_statistics'

            enum letter_grade: { a: 0, b: 1, c: 2, d: 3, f: 4 }

            class << self
              def letter_grade_for(object)
                if object['critical'].to_i > 0
                  letter_grades[:f]
                elsif object['high'].to_i > 0 || object['unknown'].to_i > 0
                  letter_grades[:d]
                elsif object['medium'].to_i > 0
                  letter_grades[:c]
                elsif object['low'].to_i > 0
                  letter_grades[:b]
                else
                  letter_grades[:a]
                end
              end
            end
          end

          module Statistics
            class UpdateService
              LETTER_GRADE_SQL = <<~SQL.freeze
                CASE
                WHEN TARGET.critical + EXCLUDED.critical > 0 THEN
                  #{Migratable::Vulnerabilities::Statistic.letter_grades[:f]}
                WHEN TARGET.high + TARGET.unknown + EXCLUDED.high + EXCLUDED.unknown > 0 THEN
                  #{Migratable::Vulnerabilities::Statistic.letter_grades[:d]}
                WHEN TARGET.medium + EXCLUDED.medium > 0 THEN
                  #{Migratable::Vulnerabilities::Statistic.letter_grades[:c]}
                WHEN TARGET.low + EXCLUDED.low > 0 THEN
                  #{Migratable::Vulnerabilities::Statistic.letter_grades[:b]}
                ELSE
                  #{Migratable::Vulnerabilities::Statistic.letter_grades[:a]}
                END
              SQL

              UPSERT_SQL = <<~SQL.freeze
                INSERT INTO #{Migratable::Vulnerabilities::Statistic.table_name} AS target (project_id, %{insert_attributes}, letter_grade, created_at, updated_at)
                  VALUES (%{project_id}, %{insert_values}, %{letter_grade}, now(), now())
                ON CONFLICT (project_id)
                  DO UPDATE SET
                    %{update_values}, letter_grade = (#{LETTER_GRADE_SQL}), updated_at = now()
              SQL

              def self.update_for(vulnerability_read)
                new(vulnerability_read).execute
              end

              def initialize(vulnerability_read)
                self.vulnerability_read = vulnerability_read
              end

              def execute
                connection.execute(upsert_sql)
              end

              private

              attr_accessor :vulnerability_read

              delegate :connection, to: Migratable::Vulnerabilities::Statistic, private: true
              delegate :quote, :quote_column_name, to: :connection, private: true

              def upsert_sql
                format(
                  UPSERT_SQL,
                  project_id: vulnerability_read.project_id,
                  insert_attributes: insert_attributes,
                  insert_values: insert_values,
                  letter_grade: letter_grade,
                  update_values: update_values
                )
              end

              def insert_attributes
                ['total', vulnerability_read.severity].map { |attribute| quote_column_name(attribute) }.join(', ')
              end

              def insert_values
                [-1, -1].map { |value| quote(value) }.join(', ')
              end

              def letter_grade
                quote(Migratable::Vulnerabilities::Statistic.letter_grade_for(changes))
              end

              def changes
                # when vulnerabilities are resolved, we decrement the total number of
                # vulnerabilities, as well as the number of vulnerabilities matching
                # the severity level.
                #
                # For example, if we have the following vulnerability stats:
                #
                # { total: 10, critical: 4, medium: 6 }
                #
                # and the vulnerability being resolved has a severity level of medium, the
                # statistics will become:
                #
                # { total: 9, critical: 4, medium: 5}
                @changes ||= { "total" => -1, vulnerability_read.severity => -1 }
              end

              def update_values
                changes.map do |attribute, value|
                  column_name = quote_column_name(attribute)
                  quoted_value = quote(value)

                  "#{column_name} = GREATEST(TARGET.#{column_name} + #{quoted_value}, 0)"
                end.join(', ')
              end
            end
          end

          class Scanner < ApplicationRecord
            self.table_name = "vulnerability_scanners"
          end
        end
      end

      # There are about 53,000 records in the vulnerability_scanners table which match the removed scanners.
      # We cache them to avoid a separate SQL query every time we want to check whether a vulnerability
      # belongs to a removed scanner. It'll take less than 500 KB of memory to store this cache.
      def build_removed_scanner_ids_cache
        Migratable::Vulnerabilities::Scanner.where(external_id: REMOVED_SCANNERS.keys)
          .to_h { |scanner| [scanner.id, true] }
      end

      def perform
        removed_scanner_ids_cache = build_removed_scanner_ids_cache

        user_id = Users::Internal.security_bot.id

        each_sub_batch do |sub_batch|
          connection.transaction do
            sub_batch.each do |vulnerability_read|
              resolve_vulnerability(
                user_id,
                Migratable::Vulnerabilities::Read.new(vulnerability_read.attributes),
                removed_scanner_ids_cache
              )
            end
          end
        end
      end

      private

      def vulnerability_belongs_to_removed_scanner?(vulnerability_read, removed_scanner_ids_cache)
        removed_scanner_ids_cache[vulnerability_read.scanner_id]
      end

      def resolve_vulnerability(user_id, vulnerability_read, removed_scanner_ids_cache)
        # Don't resolve the vulnerability unless it belongs to one of the removed scanners.
        # We could also implement this by filtering the query using the
        # Vulnerability::Read#with_scanner_external_ids scope, however, this scope will time out
        # with scanners that have a small number of vulnerabilities, such as `nodejs_scan` which
        # only has about `12,500` vulnerabilities, out of a total of `101 million` vulnerabilities.
        return unless vulnerability_belongs_to_removed_scanner?(vulnerability_read, removed_scanner_ids_cache)

        vulnerability_id = vulnerability_read.vulnerability_id

        create_state_transition(vulnerability_id, user_id)

        resolve(vulnerability_id, user_id)

        remove_dismissal_reason(vulnerability_read.id)

        create_system_note_with_metadata(vulnerability_read, user_id)

        update_vulnerability_statistics(vulnerability_read)
      end

      # https://gitlab.com/gitlab-org/gitlab/blob/18dc5fe8566e/ee/app/services/vulnerabilities/base_state_transition_service.rb#L15
      def create_state_transition(vulnerability_id, user_id)
        connection.execute(<<~SQL)
          INSERT INTO "vulnerability_state_transitions"
          ("vulnerability_id", "from_state", "to_state", "created_at", "updated_at", "author_id", "comment")
          VALUES (#{vulnerability_id}, #{Migratable::Enums::Vulnerability.vulnerability_states[:detected]},
          #{Migratable::Enums::Vulnerability.vulnerability_states[:resolved]}, now(), now(), #{user_id},
          '#{RESOLVED_VULNERABILITY_COMMENT}')
        SQL
      end

      # https://gitlab.com/gitlab-org/gitlab/blob/18dc5fe8566e/ee/app/services/vulnerabilities/base_service.rb#L26
      def resolve(vulnerability_id, user_id)
        connection.execute(<<~SQL)
          UPDATE "vulnerabilities" SET "state" = #{Migratable::Enums::Vulnerability.vulnerability_states[:resolved]},
           "resolved_by_id" = #{user_id}, "resolved_at" = now()
           WHERE "vulnerabilities"."id" = #{vulnerability_id}
        SQL
      end

      # https://gitlab.com/gitlab-org/gitlab/blob/18dc5fe8566e/ee/app/services/vulnerabilities/base_state_transition_service.rb#L37
      def remove_dismissal_reason(vulnerability_read_id)
        connection.execute(<<~SQL)
          UPDATE "vulnerability_reads" SET "dismissal_reason" = NULL
          WHERE "vulnerability_reads"."id" = #{vulnerability_read_id}
        SQL
      end

      # https://gitlab.com/gitlab-org/gitlab/blob/18dc5fe8566e/app/services/system_notes/base_service.rb#L19
      def create_system_note_with_metadata(vulnerability_read, user_id)
        project_id = vulnerability_read.project_id
        namespace_id = vulnerability_read.namespace_id
        vulnerability_id = vulnerability_read.vulnerability_id

        # https://gitlab.com/gitlab-org/gitlab/blob/18dc5fe8566e/app/models/discussion.rb#L71-71
        # rubocop:disable Fips/SHA1 -- disable this cop to maintain parity with app/models/discussion.rb
        # a valid discussion_id is required for responding to vulnerability comments
        discussion_id = Digest::SHA1.hexdigest("discussion-vulnerability-#{vulnerability_id}-#{SecureRandom.hex}")
        # rubocop:enable Fips/SHA1

        created_note = connection.select_one(<<~SQL)
          INSERT INTO "notes" ("note", "noteable_type", "author_id", "created_at", "updated_at",
          "project_id", "noteable_id", "system", "discussion_id", "namespace_id")
          VALUES ('#{RESOLVED_VULNERABILITY_COMMENT}', 'Vulnerability', #{user_id}, now(), now(),
          #{project_id}, #{vulnerability_id}, TRUE, '#{discussion_id}', #{namespace_id}) RETURNING "id"
        SQL

        note_id = created_note['id']

        connection.execute(<<~SQL)
          INSERT INTO "system_note_metadata" ("action", "created_at", "updated_at", "note_id")
          VALUES ('vulnerability_resolved', now(), now(), #{note_id})
        SQL

        note_id
      end

      # https://gitlab.com/gitlab-org/gitlab/blob/18dc5fe8566e/ee/app/services/vulnerabilities/base_service.rb#L22
      def update_vulnerability_statistics(vulnerability_read)
        Migratable::Vulnerabilities::Statistics::UpdateService.update_for(vulnerability_read)
      end
    end
  end
end
