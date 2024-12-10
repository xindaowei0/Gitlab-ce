# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Git::WikiPushService, :services, feature_category: :wiki do
  it_behaves_like 'Git::WikiPushService#execute', :project_wiki
end
