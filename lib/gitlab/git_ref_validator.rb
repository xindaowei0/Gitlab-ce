# frozen_string_literal: true

# Gitaly note: JV: does not need to be migrated, works without a repo.

module Gitlab
  module GitRefValidator
    extend self

    EXPANDED_PREFIXES = %w[refs/heads/ refs/remotes/].freeze
    DISALLOWED_PREFIXES = %w[-].freeze

    # There are few checks that a Git reference should pass through to be valid reference.
    # The link contains some rules that have been added to this validator.
    # https://mirrors.edge.kernel.org/pub/software/scm/git/docs/git-check-ref-format.html
    # We have skipped some checks that are optional and can be skipped for exception.
    # We also check for control characters, More info on ctrl chars - https://ruby-doc.org/core-2.7.0/Regexp.html#class-Regexp-label-Character+Classes
    INVALID_CHARS = Regexp.union('..', '\\', '@', '@{', ' ', '~', '^', ':', '*', '?', '[', /[[:cntrl:]]/).freeze
    GIT_REF_LENGTH = (1..1024)

    # Validates a given name against the git reference specification
    #
    # Returns true for a valid reference name, false otherwise
    def validate(ref_name, skip_head_ref_check: false)
      return false if ref_name.to_s.empty? # #blank? raises an ArgumentError for invalid encodings
      return false if ref_name.start_with?(*(EXPANDED_PREFIXES + DISALLOWED_PREFIXES))
      return false if ref_name == 'HEAD' && !skip_head_ref_check

      !invalid_character?("refs/heads/#{ref_name}")
    end

    def validate_merge_request_branch(ref_name)
      return false if ref_name.to_s.empty?
      return false if ref_name.start_with?(*DISALLOWED_PREFIXES)

      expanded_name = if ref_name.start_with?(*EXPANDED_PREFIXES)
                        ref_name
                      else
                        "refs/heads/#{ref_name}"
                      end

      !invalid_character?(expanded_name)
    end

    private

    def invalid_character?(revision)
      revision.nil? ||
        revision.start_with?('-') ||
        revision.end_with?('.') ||
        GIT_REF_LENGTH.exclude?(revision.length) ||
        INVALID_CHARS.match?(revision)

    rescue ArgumentError
      true
    end
  end
end
