# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillOrganizationPlaceholderUsers, feature_category: :organization do
  let(:organization_users) { table(:organization_users) }
  let(:users) { table(:users) }
  let(:user_type) { HasUserType::USER_TYPES[:placeholder] }

  let!(:organization) { table(:organizations).create!(id: 1, name: 'MyOrg', path: 'my-org') }
  let!(:valid_user) { table(:users).create!(user_type: user_type, email: 'a@example.com', projects_limit: 10) }
  let!(:org_user) { organization_users.create!(user_id: valid_user.id, organization_id: organization.id) }
  let!(:invalid_user) { table(:users).create!(user_type: user_type, email: 'b@example.com', projects_limit: 10) }

  let(:migration) do
    described_class.new(
      start_id: valid_user.id,
      end_id: invalid_user.id,
      batch_table: :users,
      batch_column: :id,
      sub_batch_size: 100,
      pause_ms: 2.minutes,
      connection: ApplicationRecord.connection
    )
  end

  def organizations(user_id)
    ApplicationRecord.connection.exec_query(
      "SELECT organization_id FROM organization_users WHERE user_id = $1",
      "SQL",
      [user_id]
    ).flat_map(&:values)
  end

  describe '#perform' do
    subject(:perform_migration) { migration.perform }

    it 'assigns organization with id=1 if user does not have a record' do
      expect { perform_migration }.to change { organizations(invalid_user.id) }.from([]).to([1])
    end

    it 'does not change valid user' do
      expect { perform_migration }.not_to change { organizations(valid_user.id) }
    end
  end
end
