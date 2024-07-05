# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

# rubocop:disable Metrics/ClassLength -- we need to keep the logic in a single class
module Gitlab
  module BackgroundMigration
    class ResolveVulnerabilitiesForRemovedAnalyzers < BatchedMigrationJob
      operation_name :resolve_vulnerabilities_for_removed_analyzers
      feature_category :static_application_security_testing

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
        phpcs_security_audit
      ].index_with { true }

      module Migratable
        module Gitlab
          module MarkdownCache
            CACHE_COMMONMARK_VERSION = 33
          end
        end

        class SystemNoteMetadata < ApplicationRecord
        end

        class Note < ApplicationRecord
          has_one :system_note_metadata, class_name: 'Migratable::SystemNoteMetadata'
        end

        class User < ApplicationRecord
        end

        class VulnerabilityUserMention < ApplicationRecord
        end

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

              def self.update_for(vulnerability)
                new(vulnerability).execute
              end

              def initialize(vulnerability)
                self.vulnerability = vulnerability
              end

              def execute
                connection.execute(upsert_sql)
              end

              private

              attr_accessor :vulnerability

              delegate :connection, to: Migratable::Vulnerabilities::Statistic, private: true
              delegate :quote, :quote_column_name, to: :connection, private: true

              def upsert_sql
                format(
                  UPSERT_SQL,
                  project_id: vulnerability.project_id,
                  insert_attributes: insert_attributes,
                  insert_values: insert_values,
                  letter_grade: letter_grade,
                  update_values: update_values
                )
              end

              def insert_attributes
                ['total', vulnerability.severity].map { |attribute| quote_column_name(attribute) }.join(', ')
              end

              def insert_values
                [-1, -1].map { |value| quote(value) }.join(', ')
              end

              def letter_grade
                quote(Migratable::Vulnerabilities::Statistic.letter_grade_for(changes))
              end

              def changes
                # since we're always transitioning from an "active" `detected` state
                # to a "passive" `resolved` state, we need to decrement the total number
                # of vulnerabilities, as well as the number of vulnerabilities for
                # the given severity level.
                @changes ||= { "total" => -1, vulnerability.severity => -1 }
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

          class StateTransition < ApplicationRecord
            self.table_name = "vulnerability_state_transitions"

            belongs_to :vulnerability, class_name: 'Migratable::Vulnerability', inverse_of: :state_transitions
            # belongs_to :author, class_name: 'Migratable::User', inverse_of: :vulnerability_state_transitions

            enum from_state: Migratable::Enums::Vulnerability.vulnerability_states, _prefix: true
            enum to_state: Migratable::Enums::Vulnerability.vulnerability_states, _prefix: true
          end
        end

        class Vulnerability < ApplicationRecord
          has_many :state_transitions, class_name: 'Migratable::Vulnerabilities::StateTransition',
            inverse_of: :vulnerability

          enum state: Migratable::Enums::Vulnerability.vulnerability_states
          enum severity: Migratable::Enums::Vulnerability.severity_levels, _prefix: :severity
        end
      end

      def perform
        # TODO: can we use this user in a migration?
        user = Users::Internal.security_bot

        # https://gitlab.com/gitlab-org/gitlab/blob/18dc5fe8566e/app/models/concerns/cache_markdown_field.rb#L54-54
        note_html = Banzai::Renderer.cacheless_render_field(Note.new(note: RESOLVED_VULNERABILITY_COMMENT), :note)

        detected_state = Migratable::Enums::Vulnerability.vulnerability_states[:detected]

        each_sub_batch do |sub_batch|
          connection.transaction do
            sub_batch.where(state: [detected_state]).find_each do |vulnerability_read|
              resolve_vulnerability(user, vulnerability_read, note_html)
            end
          end
        end
      end

      private

      def resolve_vulnerability(user, vulnerability_read, note_html)
        scanner = Migratable::Vulnerabilities::Scanner.find(vulnerability_read.scanner_id)

        return unless REMOVED_SCANNERS[scanner.external_id]

        vulnerability = Migratable::Vulnerability.find(vulnerability_read.vulnerability_id)

        create_state_transition_for(vulnerability, user)

        mark_vulnerability_as_resolved(vulnerability, user)

        remove_dismissal_reason_from(vulnerability_read)

        create_system_note_with_metadata(vulnerability, user, note_html)

        # note_id = create_system_note_with_metadata(vulnerability, user, note_html)
        # delete_user_mentions(vulnerability, note_id)

        update_vulnerability_statistics(vulnerability)
      end

      # https://gitlab.com/gitlab-org/gitlab/blob/18dc5fe8566e/ee/app/services/vulnerabilities/base_state_transition_service.rb#L15
      def create_state_transition_for(vulnerability, user)
        Migratable::Vulnerabilities::StateTransition.create(
          vulnerability: vulnerability,
          from_state: vulnerability.state,
          to_state: :resolved,
          author_id: user.id,
          comment: RESOLVED_VULNERABILITY_COMMENT
        )
      end

      # https://gitlab.com/gitlab-org/gitlab/blob/18dc5fe8566e/ee/app/services/vulnerabilities/base_service.rb#L26
      def mark_vulnerability_as_resolved(vulnerability, user)
        vulnerability.update!(state: :resolved, resolved_by_id: user.id, resolved_at: Time.current)
      end

      # https://gitlab.com/gitlab-org/gitlab/blob/18dc5fe8566e/ee/app/services/vulnerabilities/base_state_transition_service.rb#L37
      def remove_dismissal_reason_from(vulnerability_read)
        vulnerability_read.update!(dismissal_reason: nil)
      end

      # https://gitlab.com/gitlab-org/gitlab/blob/18dc5fe8566e/app/services/system_notes/base_service.rb#L19
      def create_system_note_with_metadata(vulnerability, user, note_html)
        # https://gitlab.com/gitlab-org/gitlab/blob/18dc5fe8566e/app/models/discussion.rb#L71-71
        # rubocop:disable Fips/SHA1 -- disable this cop to maintain parity with app/models/discussion.rb
        discussion_id = Digest::SHA1.hexdigest("discussion-vulnerability-#{vulnerability.id}-#{SecureRandom.hex}")
        # rubocop:enable Fips/SHA1

        # https://gitlab.com/gitlab-org/gitlab/blob/18dc5fe8566e/app/models/concerns/cache_markdown_field.rb#L132-132
        cached_markdown_version = (Migratable::Gitlab::MarkdownCache::CACHE_COMMONMARK_VERSION << 16)

        Migratable::Note.create!(project_id: vulnerability.project_id, author_id: user.id, system: true,
          note: RESOLVED_VULNERABILITY_COMMENT, noteable_id: vulnerability.id, noteable_type: 'Vulnerability',
          note_html: note_html,
          cached_markdown_version: cached_markdown_version,
          discussion_id: discussion_id,
          # https://gitlab.com/gitlab-org/gitlab/blob/18dc5fe8566e/app/services/system_notes/base_service.rb#L17
          system_note_metadata: Migratable::SystemNoteMetadata.new(action: 'vulnerability_resolved'))
      end

      # https://gitlab.com/gitlab-org/gitlab/blob/18dc5fe8566e/app/models/concerns/cache_markdown_field.rb#L180
      def delete_user_mentions(vulnerability, note_id)
        # TODO: is this necessary? How is it possible to have a user mention with the note_id that was
        # just created by create_system_note_with_metadata?
        Migratable::VulnerabilityUserMention.delete_by(vulnerability_id: vulnerability.id, note_id: note_id)
      end

      # https://gitlab.com/gitlab-org/gitlab/blob/18dc5fe8566e/ee/app/services/vulnerabilities/base_service.rb#L22
      def update_vulnerability_statistics(vulnerability)
        Migratable::Vulnerabilities::Statistics::UpdateService.update_for(vulnerability)
      end
    end
  end
end
# rubocop:enable Metrics/ClassLength
