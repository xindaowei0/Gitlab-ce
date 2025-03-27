# frozen_string_literal: true

module Banzai
  module Filter
    # Replaces placeholders for broadcast messages with data from the current
    # user or the instance.
    class PlaceholderFilter < HTML::Pipeline::Filter
      prepend Concerns::TimeoutFilterHandler
      prepend Concerns::PipelineTimingCheck

      # This structure sets the placeholders that the urls
      # can have. This hash also sets which action to ask when
      # the placeholder is found.
      PLACEHOLDERS = {
        'project_path' => ->(context) { context[:project]&.full_path },
        'project_title' => ->(context) { context[:project]&.title },
        'project_name' => ->(context) { context[:project]&.path },
        'project_id' => ->(context) { context[:project]&.id },
        'project_namespace' => ->(context) { context[:project]&.project_namespace&.to_param },
        'group_name' => ->(context) { context[:project]&.group&.to_param || context[:group].to_param },
        'gitlab_server' => ->(_context) { Gitlab.config.gitlab.host },
        'gitlab_pages_domain' => ->(_context) { Gitlab.config.pages.host },
        'default_branch' => ->(context) { context[:project]&.default_branch },
        'commit_sha' => ->(context) { context[:project]&.commit&.sha },
        'latest_tag' => ->(context) do
          TagsFinder.new(context[:project]&.repository, per_page: 1, sort: 'updated_desc')&.execute.first&.name if context[:project]&.repository
        end
      }.freeze

      # This regex is built dynamically using the keys from the PLACEHOLDER struct.
      # So, we can easily add new placeholder just by modifying the PLACEHOLDER hash.
      # This regex will build the new PLACEHOLDER_REGEX with the new information
      PLACEHOLDERS_REGEX = /(#{PLACEHOLDERS.keys.join('|')})/

      # TEXT_QUERY = %(descendant-or-self::text()[
      #   contains(., '#\{')
      # ] | descendant-or-self::a[@href and not(@href = "")])
      TEXT_QUERY = %(descendant-or-self::text()[
        contains(., '%\{')
      ])

      XPATH = 'descendant-or-self::text()[contains(., \'%{\')] | descendant-or-self::a'
      XPATHA = 'descendant-or-self::a[@href]'
      XPATHB = 'descendant-or-self::img[@src]'

      # CSS = '[href]'
      # XPATH = Gitlab::Utils::Nokogiri.css_to_xpath(CSS).freeze

      def call
        binding.pry
        doc.xpath(XPATHA).each do |node|
          replace_link_placeholders(node)
        end

        doc.xpath(XPATHB).each do |node|
          replace_link_placeholders(node)
        end

        doc.xpath(TEXT_QUERY).each do |node|
          replace_text_placeholders(node)
        end

        doc
      end

      private

      def replace_text_placeholders(node)
        node.content =
          Gitlab::StringPlaceholderReplacer.replace_string_placeholders(node.content, PLACEHOLDERS_REGEX) do |arg|
          replace_placeholder_action(PLACEHOLDERS[arg])
        end

        node
      end

      def replace_link_placeholders(node)
        href = link_href(node) || img_src(node)

        href.value = Gitlab::StringPlaceholderReplacer.replace_string_placeholders(href.value, PLACEHOLDERS_REGEX) do |arg|
          # CGI.escape(replace_placeholder_action(PLACEHOLDERS[arg]))
          replace_placeholder_action(PLACEHOLDERS[arg])
        end

        node
      end

      def link_href(node)
        node.element? &&
          node.name == 'a' &&
          node.attribute_nodes.find { |a| a.name == "href" }
      end

      def img_src(node)
        binding.pry
        node.element? &&
          node.name == 'img' &&
          node.attribute_nodes.find { |a| a.name == "src" }
      end

      def replace_content(content, url_safe_encoding: false)
        placeholders.each do |placeholder, method|
          regex = Regexp.new("#(\{|%7B)#{placeholder}(\}|%7D)")
          value = url_safe_encoding ? CGI.escape(method.call.to_s) : method.call.to_s
          content.gsub!(regex, value)
        end

        content
      end

      def placeholders
        {
          "project_path" => -> { context[:project]&.full_path },
          "email" => -> { current_user.try(:email) },
          "name" => -> { current_user.try(:name) },
          "user_id" => -> { current_user.try(:id) },
          "username" => -> { current_user.try(:username) },
          "instance_id" => -> { Gitlab::CurrentSettings.try(:uuid) }
        }
      end

      def current_user
        context[:current_user]
      end

      # The action param represents the :symbol or Proc to call in order
      # to retrieve the return value from the project.
      # This method checks if it is a Proc and use the call method, and if it is
      # a symbol just send the action
      def replace_placeholder_action(action)
        # return unless project

        # action.is_a?(Proc) ? action.call(project) : project.public_send(action) # rubocop:disable GitlabSecurity/PublicSend
        action.call(context)
      end
    end
  end
end
