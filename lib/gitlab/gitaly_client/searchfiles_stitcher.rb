# frozen_string_literal: true

module Gitlab
  module GitalyClient
    class SearchFilesStitcher
      include Enumerable

      def initialize(rpc_response)
        @rpc_response = rpc_response
      end

      def each
        current_match = nil

        @rpc_response.each do |searchfiles_resp|
          if current_match.nil?
            searchfiles_params = searchfiles_resp.to_h.slice(*GitalyClient::Diff::ATTRS)
            # gRPC uses frozen strings by default, and we need to have an unfrozen string as it
            # gets processed further down the line. So we unfreeze the first chunk of the patch
            # in case it's the only chunk we receive for this diff.
            current_match = searchfiles_resp.match_data.dup
          else
            current_match = "#{current_match}#{searchfiles_resp.match_data}"
          end

          if searchfiles_resp.end_of_match
            yield current_match
            current_match = nil
          end
        end
      end
    end
  end
end
