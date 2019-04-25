# frozen_string_literal: true

module PipelineDelegator
  extend ActiveSupport::Concern

  included do
    delegate :merge_request_event?,
             :merge_request_ref?,
             :generic_ref_name,
             :legacy_detached_merge_request_pipeline?, to: :pipeline
  end
end