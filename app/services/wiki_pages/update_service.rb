# frozen_string_literal: true

module WikiPages
  class UpdateService < WikiPages::BaseService
    def execute(page)
      if page.update(@params)
        execute_hooks(page, 'update')
        Gitlab::UsageDataCounters::WikiPageCounter.page_edited!
      end

      page
    end
  end
end
