# frozen_string_literal: true

module Ci
  # TODO: this needs to be Ci::JobInfoPresenter that internally delegates to
  # metadata when prototype doesn't exist yet.
  class BuildMetadataPresenter < Gitlab::View::Presenter::Delegated
    TIMEOUT_SOURCES = {
      unknown_timeout_source: nil,
      project_timeout_source: 'project',
      runner_timeout_source: 'runner',
      job_timeout_source: 'job'
    }.freeze

    presents ::Ci::BuildMetadata, as: :metadata

    delegator_override :timeout_source
    def timeout_source
      return unless metadata.timeout_source?

      TIMEOUT_SOURCES[metadata.timeout_source.to_sym] ||
        metadata.timeout_source
    end
  end
end
