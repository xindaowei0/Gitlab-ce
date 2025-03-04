# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe ScheduleDeletionExtraPartitionsWebHookLogs, feature_category: :integrations do
  context 'when not on gitlab.com' do
    before do
      allow(Gitlab).to receive(:com_except_jh?).and_return(false)
    end

    describe '#up' do
      it 'does nothing' do
        expect { migrate! }.not_to change { Postgresql::DetachedPartition.count }
      end
    end

    describe '#down' do
      it 'does nothing' do
        migrate!

        expect do
          described_class.new.down
        end.not_to change { Postgresql::DetachedPartition.count }
      end
    end
  end

  describe 'when on gitlab.com' do
    before do
      allow(Gitlab).to receive(:com_except_jh?).and_return(true)
    end

    describe '#up' do
      it 'creates detached partitions records' do
        expect { migrate! }.to change { Postgresql::DetachedPartition.count }.by(2)
      end
    end

    describe '#down' do
      it 'removes detached partitions records' do
        migrate!

        expect do
          described_class.new.down
        end.to change { Postgresql::DetachedPartition.count }.by(-2)
      end
    end
  end
end
