# frozen_string_literal: true

# Gitaly note: JV: does not need to be migrated, works without a repo.

module Gitlab
  module GitRefValidator
    extend self

    EXPANDED_PREFIXES = %w[refs/heads/ refs/remotes/].freeze
    DISALLOWED_PREFIXES = %w[-].freeze

    # Validates a given name against the git reference specification
    #
    # Returns true for a valid reference name, false otherwise
    def validate(ref_name, skip_head_ref_check: false)
      return false if ref_name.to_s.empty? # #blank? raises an ArgumentError for invalid encodings
      return false if ref_name.start_with?(*(EXPANDED_PREFIXES + DISALLOWED_PREFIXES))
      return false if ref_name == 'HEAD' && !skip_head_ref_check

      valid_name?("refs/heads/#{ref_name}")
    end

    def validate_merge_request_branch(ref_name)
      return false if ref_name.to_s.empty?
      return false if ref_name.start_with?(*DISALLOWED_PREFIXES)

      expanded_name = if ref_name.start_with?(*EXPANDED_PREFIXES)
                        ref_name
                      else
                        "refs/heads/#{ref_name}"
                      end

      valid_name?(expanded_name)
    end

    # Check if a reference name is well-formed. See https://git-scm.com/docs/git-check-ref-format.
    #
    # @param ref_name [String] the reference name to validate
    # @return [Boolean] true if the reference name is valid, false if not
    def valid_name?(ref_name)
      return false unless ref_name.is_a?(String)
      return false if ref_name.empty?
      return false if ref_name.start_with?('/')
      return false if ref_name.end_with?('/')

      segments = ref_name.split('/')

      return false if segments.empty?
      return false unless segments.all? { |segment| valid_segment?(segment) }

      # Special handling for single-level references
      return all_caps_and_underscore?(segments.first) if segments.length == 1

      # Multi-level references: first segment cannot be all caps and underscores
      return false if all_caps_and_underscore?(segments.first)

      true
    rescue ArgumentError
      false
    end

    # Validate a single segment of a reference name
    def valid_segment?(segment)
      return false if segment.empty?
      return false if segment.start_with?('.')
      return false if segment.end_with?('.')
      return false if segment.include?('..')
      return false if segment.include?('@{')
      return false if segment.end_with?('.lock')

      segment.each_char.none? { |char| invalid_char?(char) }
    end

    # Check if a character is invalid in reference names.
    def invalid_char?(char)
      case char
      when '~', '^', ':', '\\', '?', '[', '*', ' '
        true
      when "\x00".."\x1f", "\x7f" # ASCII control characters (0-31, 127)
        true
      else
        false
      end
    end

    # Check if a name contains only capital letters and underscores,
    # and begins and ends with a letter. Examples: HEAD, FETCH_HEAD.
    def all_caps_and_underscore?(name)
      return false if name.nil? || name.empty?
      return false if name.start_with?('_') || name.end_with?('_')

      name.match?(/\A[A-Z_]+\z/)
    end
  end
end
