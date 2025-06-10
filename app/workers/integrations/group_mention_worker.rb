# frozen_string_literal: true

module Integrations
  class GroupMentionWorker
    include ApplicationWorker

    idempotent!
    feature_category :integrations
    deduplicate :until_executed
    data_consistency :delayed
    urgency :low

    worker_has_external_dependencies!

    def perform(params)
      params = params.with_indifferent_access

      mentionable_type = params[:mentionable_type]
      mentionable_id = params[:mentionable_id]
      hook_data = params[:hook_data]
      is_confidential = params[:is_confidential]

      mentionable = case mentionable_type
                    when 'Issue'
                      Issue.find_by_id(mentionable_id)
                    when 'MergeRequest'
                      MergeRequest.find_by_id(mentionable_id)
                    else
                      Sidekiq.logger.error(
                        message: 'Integrations::GroupMentionWorker: mentionable not supported',
                        mentionable_type: mentionable_type,
                        mentionable_id: mentionable_id
                      )
                      nil
                    end

      return if mentionable.nil?

      Integrations::GroupMentionService.new(mentionable, hook_data: hook_data, is_confidential: is_confidential).execute
    end
  end
end
