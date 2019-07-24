# frozen_string_literal: true

module Gitlab
  module Metrics
    module Dashboard
      module Errors
        MissingPanelError = Class.new(StandardError)

        PROCESSING_ERROR = Gitlab::Metrics::Dashboard::Stages::BaseStage::DashboardProcessingError
        NOT_FOUND_ERROR = Gitlab::Template::Finders::RepoTemplateFinder::FileNotFoundError

        def process_error(error)
          case error
          when PROCESSING_ERROR
            error(error.message, :unprocessable_entity)
          when NOT_FOUND_ERROR
            error("#{dashboard_path} could not be found.", :not_found)
          when MissingPanelError
            error(error.message, :not_found)
          else
            raise error
          end
        end

        def missing_panels!(opts)
          raise MissingPanelError.new("Missing panels matching properties #{opts}")
        end
      end
    end
  end
end
