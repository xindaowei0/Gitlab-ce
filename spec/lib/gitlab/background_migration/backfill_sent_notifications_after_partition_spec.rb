# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillSentNotificationsAfterPartition, feature_category: :team_planning do
  let(:sent_notifications) { table(:sent_notifications) }
  let(:p_sent_notiications) { partitioned_table(:sent_notifications_7abbf02cb6) }

  it 'runs successfully' do
  end
end
