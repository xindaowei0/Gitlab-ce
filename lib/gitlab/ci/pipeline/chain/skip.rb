# frozen_string_literal: true

module Gitlab
  module Ci
    module Pipeline
      module Chain
        class Skip < Chain::Base
          include ::Gitlab::Utils::StrongMemoize

          SKIP_PATTERN = /\[(ci[ _-]skip|skip[ _-]ci)\]/i

          def perform!
            return unless skip_ci_detected?

            if Feature.enabled?(:persist_pipeline_errors_outside_sequence, project)
              @command.creation_exit_status.skipped!
            elsif @command.save_incompleted
              # Project iid must be called outside a transaction, so we ensure it is set here
              # otherwise it may be set within the state transition transaction of the skip call
              # which it will lock the InternalId row for the whole transaction
              @pipeline.ensure_project_iid!

              @pipeline.skip
            end
          end

          def break?
            skip_ci_detected?
          end

          private

          def skip_ci_detected?
            return false if @command.ignore_skip_ci

            commit_message_skips_ci? || push_option_skips_ci?
          end

          def commit_message_skips_ci?
            return false unless @pipeline.git_commit_message

            !!(@pipeline.git_commit_message =~ SKIP_PATTERN)
          end
          strong_memoize_attr :commit_message_skips_ci?

          def push_option_skips_ci?
            @command.push_options.present? &&
              @command.push_options.deep_symbolize_keys.dig(:ci, :skip).present?
          end
        end
      end
    end
  end
end

Gitlab::Ci::Pipeline::Chain::Skip.prepend_mod
