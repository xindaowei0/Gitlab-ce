# frozen_string_literal: true

module ProtectedBranchHelpers
  def set_allowed_to(operation, option = 'Maintainers', form: '.js-new-protected-branch')
    within form do
      find(".js-allowed-to-#{operation}").click
      wait_for_requests

      within('.dropdown-content') do
        Array(option).each { |opt| click_on(opt) }
      end

      find(".js-allowed-to-#{operation}").click # needed to submit form in some cases
    end
  end

  def set_protected_branch_name(branch_name)
    find('.js-protected-branch-select').click
    find('.dropdown-input-field').set(branch_name)
    click_on("Create wildcard #{branch_name}")
  end

  def set_defaults
    find(".js-allowed-to-merge").click
    within('.qa-allowed-to-merge-dropdown') do
      expect(first("li")).to have_content("Roles")
      find(:link, 'No one').click
    end

    find(".js-allowed-to-push").click
    within('.qa-allowed-to-push-dropdown') do
      expect(first("li")).to have_content("Roles")
      find(:link, 'No one').click
    end
  end
end
