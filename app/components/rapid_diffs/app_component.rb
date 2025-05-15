# frozen_string_literal: true

module RapidDiffs
  class AppComponent < ViewComponent::Base
    renders_one :diffs_list

    def initialize(
      diffs_slice:,
      reload_stream_url:,
      stream_url:,
      show_whitespace:,
      diff_view:,
      update_user_endpoint:,
      diffs_stats_endpoint:,
      diff_files_endpoint:,
      should_sort_metadata_files: false,
      lazy: false
    )
      @diffs_slice = diffs_slice
      @reload_stream_url = reload_stream_url
      @stream_url = stream_url
      @show_whitespace = show_whitespace
      @diff_view = diff_view
      @update_user_endpoint = update_user_endpoint
      @diffs_stats_endpoint = diffs_stats_endpoint
      @diff_files_endpoint = diff_files_endpoint
      @should_sort_metadata_files = should_sort_metadata_files
      @lazy = lazy
    end

    def app_data
      {
        diffs_stream_url: stream_url,
        reload_stream_url: reload_stream_url,
        diffs_stats_endpoint: @diffs_stats_endpoint,
        diff_files_endpoint: @diff_files_endpoint,
        should_sort_metadata_files: @should_sort_metadata_files,
        show_whitespace: @show_whitespace,
        diff_view_type: @diff_view,
        update_user_endpoint: @update_user_endpoint
      }
    end

    def parallel_view?
      @diff_view == :parallel
    end

    def stream_url
      return unless @stream_url
      return merge_params(@stream_url, **stream_params) unless stream_params.keys.empty?

      @stream_url
    end

    def reload_stream_url
      return merge_params(@reload_stream_url, **stream_params) unless stream_params.keys.empty?

      @reload_stream_url
    end

    def stream_params
      params = {}
      params[:disable_syntax_highlight] = true if disable_syntax_highlight?
      params[:disable_streaming] = true if disable_streaming?
      params
    end

    def disable_syntax_highlight?
      Feature.enabled?(:rapid_diffs_debug, helpers.current_user) &&
        request.params[:disable_syntax_highlight] == 'true'
    end

    def disable_streaming?
      Feature.enabled?(:rapid_diffs_debug, helpers.current_user) &&
        request.params[:disable_streaming] == 'true'
    end

    def empty_diff?
      @diffs_slice.nil? || @diffs_slice.empty?
    end

    def browser_visible?
      helpers.cookies[:file_browser_visible] != 'false'
    end

    def initial_browser_width
      Integer(helpers.cookies[:mr_tree_list_width])
    rescue StandardError
      nil
    end

    def sidebar_style
      styles = []
      styles << "width: #{initial_browser_width}px;" if initial_browser_width
      styles << "display: none;" unless browser_visible?
      styles.join(' ')
    end

    private

    def merge_params(url, **params)
      uri = URI(url)
      query_params = URI.decode_www_form(uri.query || "")
      params.each do |key, value|
        query_params << [key.to_s, value.to_s]
      end
      uri.query = URI.encode_www_form(query_params)
      uri.to_s
    end
  end
end
