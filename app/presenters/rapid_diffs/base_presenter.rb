# frozen_string_literal: true

module RapidDiffs
  class BasePresenter < Gitlab::View::Presenter::Delegated
    include DiffHelper

    delegator_override_with DiffHelper

    attr_reader :controller

    delegate :cookies, :params, to: :view_context
    delegate_missing_to :controller

    def initialize(subject, controller)
      super(subject)
      @controller = controller
    end

    def diffs_stream_url
      return if offset.nil? || offset > diffs_count

      diffs_stream_resource_url(offset: offset, diff_view: diff_view)
    end

    def reload_stream_url
      diffs_stream_resource_url
    end

    def diffs_slice
      return if offset.nil?

      @diffs_slice ||= resource.first_diffs_slice(offset, diff_options)
    end

    def diffs_stats_endpoint
      raise NotImplementedError
    end

    def diff_files_endpoint
      raise NotImplementedError
    end

    def diff_file_endpoint
      raise NotImplementedError
    end

    def should_sort_metadata_files?
      false
    end

    def lazy?
      offset.nil?
    end

    protected

    def offset
      5
    end

    def diffs_stream_resource_url(offset: nil, diff_view: nil)
      raise NotImplementedError
    end

    private

    def view_context
      @view_context ||= controller.view_context
    end

    def diffs_count
      @diffs_count ||= resource.diffs_for_streaming.diff_files.count
    end
  end
end
