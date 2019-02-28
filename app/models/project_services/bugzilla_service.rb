# frozen_string_literal: true

class BugzillaService < IssueTrackerService
  validates :project_url, :issues_url, :new_issue_url, presence: true, public_url: true, if: :activated?

  prop_accessor :title, :description, :project_url, :issues_url, :new_issue_url

  def title
    if properties && properties["title"].present?
      properties["title"]
    else
      "Bugzilla"
    end
  end

  def description
    if properties && properties["description"].present?
      properties["description"]
    else
      "Bugzilla issue tracker"
    end
  end

  def self.to_param
    "bugzilla"
  end
end
