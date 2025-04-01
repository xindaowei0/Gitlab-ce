# frozen_string_literal: true

module Ci
  # Extends pipeline reference filtering to include virtual branches
  # associated with merge requests that use the given ref as source branch.
  module PipelineRefFilterIncludingVirtualBranches
    MERGE_REQUEST_LIMIT = 100

    # Returns an array containing the original ref and any associated virtual refs
    # from merge requests that use the given ref as source branch.
    #
    # @param actor [Object] The actor to check feature flag against
    # @param ref [String, nil] The git reference to filter by
    # @param pipeline_sources [Array<String>, String, nil] The pipeline sources to consider
    # @return [Array<String>] Array of refs including the original and any virtual refs
    def ref_and_associated_virtual_refs(actor, ref, pipeline_sources = nil)
      return [ref] unless ref && Feature.enabled?(:include_virtual_refs_in_pipeline_refs_filter, actor)

      normalized_sources = Array.wrap(pipeline_sources || Pipeline.sources.keys).map(&:to_s)

      [ref].tap do |refs|
        refs.concat(merge_request_virtual_refs(ref)) if normalized_sources.include?('merge_request_event')
      end
    end

    private

    def merge_request_virtual_refs(ref)
      ::MergeRequest
        .from_source_branches(ref)
        .limit(MERGE_REQUEST_LIMIT)
        .select(:iid)
        .map(&:ref_path)
    end
  end
end
