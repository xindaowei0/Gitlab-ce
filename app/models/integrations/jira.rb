# frozen_string_literal: true

# Accessible as Project#external_issue_tracker
module Integrations
  class Jira < Integration
    include Integrations::Base::Jira
  end
end
