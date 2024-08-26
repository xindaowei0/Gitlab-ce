# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Import::PlaceholderUserDeletionWorker, feature_category: :importers do
  let!(:user) { create(:user) }

  let(:job_args) { user.id }

  it 'deletes the user' do
    perform_multiple(job_args)
    expect(User.find_by_id(user.id)).to be_nil
  end

  context 'when the user has a Note' do
    let!(:note) { create(:note, author: user) }

    it 'does not delete the user' do
      expect { perform_multiple(job_args) }.not_to change { User.count }
    end
  end
end
