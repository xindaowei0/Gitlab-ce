# frozen_string_literal: true

module Gitlab
  module Git
    module WrapsGitalyErrors
      def wrapped_gitaly_errors(&block)
        yield block
      rescue GRPC::BadStatus => e
        # The GRPC::BadStatus is the fundamental error that serves as the basis for all other gRPC error categories,
        # including GRPC::InvalidArgument. It is essential to note that rescuing the specific exception class does not
        # account for all possible cases. In this regard, a status exception can be directly generated from
        # GRPC::BadStatus. Therefore, it is recommended that we capture and rescue the GRPC::BadStatus and assert the
        # status code to ensure adequate coverage of error cases.
        case e.code
        when GRPC::Core::StatusCodes::NOT_FOUND
          handle_not_found_error(e)
        when GRPC::Core::StatusCodes::INVALID_ARGUMENT
          raise ArgumentError, e
        when GRPC::Core::StatusCodes::DEADLINE_EXCEEDED
          raise Gitlab::Git::CommandTimedOut, e
        when GRPC::Core::StatusCodes::RESOURCE_EXHAUSTED
          handle_resource_exhausted(e)
        else
          raise Gitlab::Git::CommandError, e
        end
      end

      private

      def handle_resource_exhausted(exception)
        detail = Gitlab::GitalyClient.decode_detailed_error(exception)

        case detail.class.name
        when Gitaly::LimitError.name
          retry_after = detail&.retry_after&.seconds
          raise ResourceExhaustedError.new(
            "Upstream Gitaly has been exhausted: #{detail.error_message}. Try again later", retry_after
          )
        else
          raise ResourceExhaustedError, _("Upstream Gitaly has been exhausted. Try again later")
        end
      end

      # handle_notfound_error is called when a NOT_FOUND code is found. it further inspects the details of the error
      # and raises a more specific error.
      def handle_not_found_error(exception)
        detail = Gitlab::GitalyClient.decode_detailed_error(exception)
        raise Gitlab::Git::Repository::NoRepository unless detail.is_a?(Gitaly::FindCommitsError)

        if detail.ambiguous_ref
          raise Gitlab::Git::Repository::CommitNotFound, "ambiguous reference:#{detail.ambiguous_ref.reference}"
        end

        if detail.bad_object
          raise Gitlab::Git::Repository::CommitNotFound,
            "bad object:#{detail.bad_object.to_h[:object_id]}"
        end

        if detail.invalid_range
          raise Gitlab::Git::Repository::CommitNotFound, "invalid range:#{detail.invalid_range.range}"
        end

        raise Gitlab::Git::Repository::CommitNotFound, exception
      end
    end
  end
end
