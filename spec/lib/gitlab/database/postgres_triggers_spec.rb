# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::PostgresTrigger, type: :model, feature_category: :database do
  include Database::DatabaseHelpers

  let(:connection) { ApplicationRecord.connection }
  let(:table_name) { 'foo' }
  let(:trigger) { create(:postgres_trigger, table_name: table_name) }

  before do
    swapout_view_for_table(:postgres_triggers, connection: connection)
  end

  describe 'scopes' do
    describe '.by_table_name' do
      subject(:by_table_name) { described_class.by_table_name(table_name) }

      it 'returns all triggers for a given table' do
        expect(by_table_name).to include(trigger)
      end
    end
  end
end
