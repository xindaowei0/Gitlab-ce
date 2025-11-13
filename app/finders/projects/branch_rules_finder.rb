# frozen_string_literal: true

module Projects
  class BranchRulesFinder
    Page = Struct.new(:rules, :end_cursor, :has_next_page)

    def initialize(project, custom_rules:, protected_branches:)
      @project = project
      @custom_rules = custom_rules
      @protected_branches = protected_branches
    end

    def execute(after: nil, limit: 20)
      limit = [limit || 20, 100].min
      decoded_cursor = decode_cursor(after)

      case decoded_cursor
      when nil
        paginate_from_start(limit)
      when String
        paginate_after_custom_rule(decoded_cursor, limit)
      else
        paginate_after_protected_branch_rule(decoded_cursor, limit)
      end
    end

    private

    attr_reader :project, :custom_rules, :protected_branches

    def paginate_from_start(limit)
      return custom_rules_page(limit) if custom_rules.size > limit

      combined_rules_page(limit)
    end

    def paginate_after_custom_rule(cursor, limit)
      index = custom_rule_index(cursor)
      return paginate_after_protected_branch_rule(nil, limit) if index.nil? || index >= custom_rules.size - 1

      combined_rules_page(limit, custom_rules[(index + 1)..])
    end

    def paginate_after_protected_branch_rule(after_cursor, limit)
      query = protected_branches
      query = query.after_name_and_id(*after_cursor) if after_cursor

      # Fetch one extra to check if there's a next page
      branches = query.limit(limit + 1).to_a
      has_next = branches.size > limit
      page_branches = branches.first(limit)

      Page.new(
        rules: page_branches.map { |pb| ::Projects::BranchRule.new(project, pb) },

        end_cursor: if has_next && page_branches.last
                      encode_cursor([page_branches.last.name,
                        page_branches.last.id])
                    end,

        has_next_page: has_next
      )
    end

    def custom_rules_page(limit)
      rules = custom_rules.first(limit)

      Page.new(rules: rules, end_cursor: encode_cursor(rules.last&.name), has_next_page: custom_rules.size > limit)
    end

    def combined_rules_page(limit, custom_rules_subset = nil)
      custom_rules_subset ||= custom_rules
      remaining_limit = limit - custom_rules_subset.size

      if remaining_limit <= 0
        custom_rules_only_page(custom_rules_subset)
      else
        custom_and_protected_rules_page(custom_rules_subset, remaining_limit)
      end
    end

    def custom_rules_only_page(custom_rules_subset)
      Page.new(
        rules: custom_rules_subset,
        end_cursor: custom_rules_subset.last&.then { |rule| encode_cursor(rule.name) },
        has_next_page: protected_branches.limit(1).exists?
      )
    end

    def custom_and_protected_rules_page(custom_rules_subset, remaining_limit)
      protected_page = paginate_after_protected_branch_rule(nil, remaining_limit)

      Page.new(
        rules: custom_rules_subset + protected_page.rules,
        end_cursor: protected_page.end_cursor,
        has_next_page: protected_page.has_next_page
      )
    end

    def custom_rule_index(cursor)
      custom_rules.index { |rule| rule.name == cursor }
    end

    def decode_cursor(cursor)
      return unless cursor

      decoded = Base64.strict_decode64(cursor)
      parsed = Gitlab::Json.parse(decoded)

      parsed.is_a?(Array) ? parsed : parsed['name']
    rescue ArgumentError, JSON::ParserError => e
      raise Gitlab::Graphql::Errors::ArgumentError, "Invalid cursor: #{e.message}"
    end

    def encode_cursor(value)
      return unless value

      cursor_value = value.is_a?(Array) ? value.to_json : { name: value }.to_json
      Base64.strict_encode64(cursor_value)
    end
  end
end
