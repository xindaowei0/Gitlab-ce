# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe FixNonexistingTimelogUsers, migration: :gitlab_main, feature_category: :team_planning do
  let(:connection) { ApplicationRecord.connection }
  let(:migration) { described_class.new }

  let(:users_table) { table(:users) }
  let(:timelogs_table) { table(:timelogs) }

  let(:user) { users_table.create!(username: generate(:username), projects_limit: 0) }
  let(:deleted_user) do
    users_table.create!(username: generate(:username), email: generate(:email), projects_limit: 0)
  end

  let!(:timelog_invalid) do
    timelogs_table.create!(user_id: deleted_user.id, time_spent: 5)
  end

  let!(:timelog_valid) do
    timelogs_table.create!(user_id: user.id, time_spent: 5)
  end

  describe '#up' do
    before do
      deleted_user.delete
    end

    it 'migrates the invalid timelog' do
      expect { migrate! }
        .to change { timelog_invalid.reload.user_id }
        .from(deleted_user.id)
        .to(Users::Internal.ghost.id)
    end

    it 'does not migrate the valid timelog' do
      expect { migrate! }
        .not_to change { timelog_valid.reload.user_id }
    end
  end
end
