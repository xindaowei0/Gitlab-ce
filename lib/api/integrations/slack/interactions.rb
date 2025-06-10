# frozen_string_literal: true

module API
  # This API endpoint handles interaction payloads sent from Slack.
  # See https://api.slack.com/interactivity/handling.
  class Integrations
    module Slack
      class Interactions < ::API::Base
        include Slack::Concerns::VerifiesRequest

        feature_category :not_owned # rubocop:todo Gitlab/AvoidFeatureCategoryNotOwned -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669

        namespace 'integrations/slack' do
          post :interactions, urgency: :low do
            service_params = Gitlab::Json.parse(params[:payload]).deep_symbolize_keys!
            response = ::Integrations::SlackInteractionService.new(service_params).execute

            status :ok

            response.payload
          rescue StandardError => e
            Gitlab::ErrorTracking.track_exception(e)

            no_content!
          end
        end
      end
    end
  end
end
