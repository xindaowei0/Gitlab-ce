# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::ProjectBotUserDetailsBotNamespaceMigration, feature_category: :system_access do
  let(:users) { table(:users) }
  let(:user_details) { table(:user_details) }
  let(:members) { table(:members) }

  let!(:project_bot1) { users.create!(user_type: :project_bot) }
  let!(:project_bot2) { users.create!(user_type: :project_bot) }
  let!(:regular_user) { users.create! }

  let!(:project_member) { members.create!() }
end
