# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Import::PlaceholderUserCleanupWorker, feature_category: :importers do
  let!(:attribute_one) do
    create(:import_placeholder_user_attribute,
      :with_deletion_attempts,
      marked_for_deletion: true
    )
  end

  let!(:attribute_two) do
    create(:import_placeholder_user_attribute,
      :marked_for_deletion
    )
  end

  let!(:attribute_three) do
    create(:import_placeholder_user_attribute)
  end

  subject(:perform) { described_class.new.perform }

  describe '#perform' do
    it_behaves_like 'an idempotent worker'

    context 'when there are placeholder users marked for deletion' do
      it 'schedules a delete worker for each marked placeholder user' do
        expect(Import::DeletePlaceholderUserWorker).to receive(:perform_async)
          .with(attribute_one.placeholder_user_id, { type: 'placeholder_user' })
        expect(Import::DeletePlaceholderUserWorker).to receive(:perform_async)
          .with(attribute_two.placeholder_user_id, { type: 'placeholder_user' })
        expect(Import::DeletePlaceholderUserWorker).not_to receive(:perform_async)
          .with(attribute_three.placeholder_user_id, { type: 'placeholder_user' })

        perform
      end

      it 'increments the deletion_attempts counter for each processed attribute', :freeze_time do
        perform

        expect(attribute_one.reload.deletion_attempts).to eq(3)
        expect(attribute_one.reload.last_deletion_attempt_at).to eq(Time.current)

        expect(attribute_two.reload.deletion_attempts).to eq(1)
        expect(attribute_two.reload.last_deletion_attempt_at).to eq(Time.current)

        expect(attribute_three.reload.deletion_attempts).to eq(0)
        expect(attribute_three.reload.last_deletion_attempt_at).to be_nil
      end
    end

    context 'when there are no placeholder users marked for deletion' do
      before do
        attribute_one.update!(marked_for_deletion: false)
        attribute_two.update!(marked_for_deletion: false)
      end

      it 'does not schedule any delete workers' do
        expect(Import::DeletePlaceholderUserWorker).not_to receive(:perform_async)

        perform
      end

      it 'does not update any attributes' do
        expect { perform }.not_to change {
          attribute_one.reload.deletion_attempts
          attribute_one.reload.last_deletion_attempt_at
          attribute_two.reload.deletion_attempts
          attribute_two.reload.last_deletion_attempt_at
          attribute_three.reload.deletion_attempts
          attribute_three.reload.last_deletion_attempt_at
        }
      end
    end
  end
end
