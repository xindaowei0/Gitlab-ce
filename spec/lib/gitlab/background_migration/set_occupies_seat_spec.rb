# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::SetOccupiesSeat, feature_category: :system_access do
  let(:member_roles) { table(:member_roles) }

  let(:guest_member_role) do
    member_roles.create!(
      name: 'Guest member role',
      base_access_level: 10,
      read_code: true,
      occupies_seat: false
    )
  end

  let(:guest_plus_member_role) do
    member_roles.create!(
      name: 'Guest+ member role',
      base_access_level: 10,
      read_vulnerability: true,
      occupies_seat: false
    )
  end

  let(:migration) do
    described_class.new(
      start_id: guest_member_role.id,
      end_id: guest_plus_member_role.id,
      batch_table: :member_roles,
      batch_column: :id,
      sub_batch_size: 2,
      pause_ms: 0,
      connection: ActiveRecord::Base.connection
    )
  end

  subject(:perform_migration) do
    migration.perform
  end

  describe '#perform' do
    it 'updates occupies_seat to true' do
      perform_migration

      expect(guest_plus_member_role.reload.occupies_seat).to eq(true)
      expect(guest_member_role.reload.occupies_seat).to eq(false)
    end
  end
end
