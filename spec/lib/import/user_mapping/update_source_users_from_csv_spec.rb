# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Import::UserMapping::UpdateSourceUsersFromCsv, feature_category: :importers do
  let_it_be(:group) { create(:group) }
  let_it_be(:user) { create(:user) }
  let_it_be(:author) { create(:user, username: 'csv_author') }
  let(:file) { fixture_file_upload('spec/fixtures/import/user_mapping/user_mapping_upload.csv') }

  let_it_be(:both_identifiers_user) { create(:user, username: 'alice-gl', email: 'alice@example.com') }
  let_it_be_with_reload(:both_identifiers_source) do
    create(:import_source_user, :pending_assignment, namespace: group, source_user_identifier: 'alice_1')
  end

  let_it_be(:user_with_email) { create(:user, email: 'bob@example.com') }
  let_it_be_with_reload(:user_with_email_source) do
    create(:import_source_user, :pending_assignment, namespace: group, source_user_identifier: 'bob_1')
  end

  let_it_be(:user_with_username) { create(:user, username: 'carl-gl') }
  let_it_be_with_reload(:user_with_username_source) do
    create(:import_source_user, :pending_assignment, namespace: group, source_user_identifier: 'carl_1')
  end

  let_it_be(:user_with_mismatch) { create(:user, username: 'denise-gl', email: 'engineer@example.com') }
  let_it_be_with_reload(:user_with_mismatch_source) do
    create(:import_source_user, :pending_assignment, namespace: group, source_user_identifier: 'denise_1')
  end

  let(:import_source_users) do
    [
      both_identifiers_source,
      user_with_email_source,
      user_with_username_source,
      user_with_mismatch_source
    ]
  end

  let(:service) do
    # do we need a project here? How do we handle file uploads with no project?
    uploader = FileUploader.new(create(:project))
    uploader.store!(file)

    described_class.new(user, group, uploader)
  end

  subject(:execute_service) { service.execute }

  describe '#execute', :aggregate_failures do
    context 'when user has permission' do
      context 'when file format is valid' do
        it 'updates the import source users' do
          expect { execute_service }
            .to change { both_identifiers_source.reload.reassign_to_user }.from(nil).to(both_identifiers_user)
            .and change { user_with_email_source.reload.reassign_to_user }.from(nil).to(user_with_email)
            .and change { user_with_username_source.reload.reassign_to_user }.from(nil).to(user_with_username)
            .and not_change { user_with_mismatch_source.reload.reassign_to_user }
        end
      end

      context 'when the CSV is missing headers', :aggregate_failures do
        let(:file) { fixture_file_upload('spec/fixtures/import/user_mapping/user_mapping_upload_missing_cols.csv') }

        it 'records the error in the response object' do
          response = execute_service

          expect(response[:success]).to eq(0)
          expect(response[:parse_error]).to eq(true)
          expect(response[:error_lines]).to match_array([1])
        end
      end
    end
  end
end
