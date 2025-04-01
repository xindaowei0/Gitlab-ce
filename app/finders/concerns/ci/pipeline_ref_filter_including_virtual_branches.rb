# frozen_string_literal: true

module Ci
  module PipelineRefFilterIncludingVirtualBranches
    MERGE_REQUEST_LIMIT = 100

    def ref_and_associated_virtual_refs(actor, ref, pipeline_sources = nil)
      return [ref] unless ref && Feature.enabled?(:include_virtual_refs_in_pipeline_refs_filter, actor)

      pipeline_sources = Array.wrap(pipeline_sources || Pipeline.sources.keys).map(&:to_s)
      [ref].tap do |refs|
        next if pipeline_sources.exclude?('merge_request_event')

        refs.concat(
          ::MergeRequest.from_source_branches(ref).limit(MERGE_REQUEST_LIMIT).select(:iid).map(&:ref_path)
        )
      end
    end
  end
end
