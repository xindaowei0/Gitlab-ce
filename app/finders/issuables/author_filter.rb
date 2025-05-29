# frozen_string_literal: true

module Issuables
  class AuthorFilter < BaseFilter
    def filter(issuables)
      filtered = by_author(issuables)
      filtered = by_author_union(filtered)
      by_negated_author(filtered)
    end

    private

    def parsed_author_ids # Move into a concern to be shared with AssigneeFilter
      return if params[:author_id] is_a?(Array)
      return if params[:author_id].to_i > 0 # Check if it is an integer or string containing integer

      parse_group_handle_to_ids
    end

    strong_memoize :parsed_author_ids

    def by_author(issuables)
      if parsed_author_ids.present?
        issuables.authored(parsed_author_ids)
      elsif params[:author_username].present?
        issuables.authored(User.by_username(params[:author_username]))
          .allow_cross_joins_across_databases(url: "https://gitlab.com/gitlab-org/gitlab/-/issues/419221")
      else
        issuables
      end
    end

    def by_author_union(issuables)
      return issuables unless or_params&.fetch(:author_username, false).present?

      issuables.authored(User.by_username(or_params[:author_username]))
        .allow_cross_joins_across_databases(url: "https://gitlab.com/gitlab-org/gitlab/-/issues/419221")
    end

    def by_negated_author(issuables)
      return issuables unless not_params.present?

      if not_parsed_author_ids.present?
        issuables.not_authored(not_parsed_author_ids)
      elsif not_params[:author_username].present?
        issuables.not_authored(User.by_username(not_params[:author_username]))
          .allow_cross_joins_across_databases(url: "https://gitlab.com/gitlab-org/gitlab/-/issues/419221")
      else
        issuables
      end
    end
  end
end
