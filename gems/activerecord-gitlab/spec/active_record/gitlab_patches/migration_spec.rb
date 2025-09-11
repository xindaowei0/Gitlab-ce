# frozen_string_literal: true

RSpec.describe ActiveRecord::GitlabPatches::Migration do
  describe '#check_pending!' do
    it 'calls check_all_pending method instead' do
      expect(ActiveRecord::Migration).to receive(:check_all_pending!)

      ActiveRecord::Migration.check_pending!
    end
  end
end
