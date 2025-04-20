# frozen_string_literal: true

module RapidDiffs
  module StreamingResource
    extend ActiveSupport::Concern
    include ActionController::Live
    include DiffHelper

    def diffs
      return render_404 unless rapid_diffs_enabled?

      streaming_start_time = Process.clock_gettime(Process::CLOCK_MONOTONIC)

      stream_headers

      offset = { offset_index: params.permit(:offset)[:offset].to_i }

      # view_context calls are not memoized, with explicit passing we are able to reuse it across renders
      stream_diff_files(streaming_diff_options.merge(offset), view_context)

      streaming_time = (Process.clock_gettime(Process::CLOCK_MONOTONIC) - streaming_start_time).round(2)
      response.stream.write "<server-timings streaming=\"#{streaming_time}\"></server-timings>"
    rescue ActionController::Live::ClientDisconnected
      # Ignored
    rescue StandardError => e
      Gitlab::AppLogger.error("Error streaming diffs: #{e.message}")
      error_component = ::RapidDiffs::StreamingErrorComponent.new(message: e.message)
      response.stream.write error_component.render_in(view_context)
    ensure
      response.stream.close
    end

    def request
      # We only need to do this in rapid diffs streaming endpoints
      # as calling `request.format` (which can happen when rendering view components
      # but can possibly happen in other places as well) can raise an exception
      # while streaming diffs.
      Request.new(super)
    end

    private

    def rapid_diffs_enabled?
      ::Feature.enabled?(:rapid_diffs, current_user, type: :wip)
    end

    def resource
      raise NotImplementedError
    end

    def streaming_diff_options
      diff_options
    end

    def view
      helpers.diff_view
    end

    def stream_diff_files(options, view_context)
      return unless resource

      diffs = resource.diffs_for_streaming(options)

      if params.permit(:offset)[:offset].blank? && diffs.diff_files.empty?
        empty_state_component = ::RapidDiffs::EmptyStateComponent.new
        response.stream.write empty_state_component.render_in(view_context)
        return
      end

      # NOTE: This is a temporary flag to test out the new diff_blobs
      if !!ActiveModel::Type::Boolean.new.cast(params.permit(:diff_blobs)[:diff_blobs])
        stream_diff_blobs(options, view_context)
      else
        stream_diff_collection(diffs.diff_files, view_context)
      end
    end

    def stream_diff_collection(diff_files, view_context)
      each_growing_slice(diff_files, 5, 2) do |slice|
        response.stream.write(render_diff_files_collection(slice, view_context))
      end
    end

    def each_growing_slice(enumerable, initial_size, growth_factor = 2)
      total_size = enumerable.respond_to?(:size) ? enumerable.size : enumerable.count

      position = 0
      slice_size = initial_size

      while position < total_size
        end_pos = [position + slice_size, total_size].min
        current_slice = []
        enumerable.each_with_index do |item, index|
          if index >= position && index < end_pos
            current_slice << item
          elsif index >= end_pos
            break
          end
        end

        yield current_slice if block_given?

        position += slice_size
        slice_size = (slice_size * growth_factor).to_i
      end
    end

    def render_diff_files_collection(diff_files, view_context)
      ::RapidDiffs::DiffFileComponent.with_collection(diff_files, parallel_view: view == :parallel)
        .render_in(view_context)
    end

    def stream_diff_blobs(options, view_context)
      resource.diffs_for_streaming(options) do |diff_files_batch|
        response.stream.write(render_diff_files_collection(diff_files_batch, view_context))
      end
    end

    class Request < SimpleDelegator
      def format
        Mime::Type.lookup("text/html")
      end
    end
  end
end
