# frozen_string_literal: true

module WikiPages
  class CreateService < WikiPages::BaseService
    COUNTER = Gitlab::UsageDataCounters::WikiPageCounter

    def execute
      project_wiki = ProjectWiki.new(@project, current_user)
      page = WikiPage.new(project_wiki)

      if page.create(@params)
        execute_hooks(page, 'create')
        COUNTER.page_created!
      end

      page
    end
  end
end
