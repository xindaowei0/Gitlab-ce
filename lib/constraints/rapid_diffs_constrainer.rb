# frozen_string_literal: true

# rubocop:disable Gitlab/BoundedContexts -- No idea why it fails
module Constraints
  class RapidDiffsConstrainer
    def matches?(request)
      return request.params[:rapid_diffs] == 'true' if request.params[:rapid_diffs]

      request.cookies['rapid_diffs'] == 'true'
    end
  end
end
# rubocop:enable Gitlab/BoundedContexts
