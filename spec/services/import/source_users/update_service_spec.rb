# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Import::SourceUsers::UpdateService, feature_category: :importers do
  let_it_be_with_reload(:placeholder_user) { create(:user, :placeholder, name: 'Placeholder', username: 'placeholder') }
  let_it_be_with_reload(:import_source_user) do
    create(:import_source_user, placeholder_user: placeholder_user, source_name: nil, source_username: nil)
  end

  let(:source_name) { 'John Doe' }
  let(:source_username) { 'johndoe' }
  let(:params) { { source_name: source_name, source_username: source_username } }

  subject(:service) { described_class.new(import_source_user, params) }

  describe '#execute' do
    it 'updates both placeholder user and source user' do
      result = service.execute

      expect(import_source_user.reload.source_name).to eq('John Doe')
      expect(import_source_user.reload.source_username).to eq('johndoe')

      expect(placeholder_user.reload.name).to eq('Placeholder John Doe')
      expect(placeholder_user.reload.username).to eq('johndoe_placeholder_user_1')

      expect(result).to be_success
    end

    it 'generates unique usernames' do
      create(:user, username: 'johndoe_placeholder_user_1')

      result = service.execute

      expect(placeholder_user.reload.username).to eq('johndoe_placeholder_user_2')
      expect(import_source_user.reload.source_username).to eq('johndoe')
      expect(result).to be_success
    end

    context 'when placeholder user fails to be updated' do
      before do
        import_source_user.placeholder_user.email = nil
      end

      it 'does not update source_user' do
        service.execute

        import_source_user.reload

        expect(import_source_user.source_name).to eq(nil)
        expect(import_source_user.reload.source_username).to eq(nil)
      end

      it 'converts Users::UpdateService hash error to ServiceResponse' do
        result = service.execute

        expect(result).to be_error
        expect(result.message).to eq("Email can't be blank")
      end
    end

    context 'when source user fails to be updated' do
      before do
        import_source_user.source_user_identifier = nil
      end

      it 'returns error' do
        result = service.execute

        expect(result).to be_error
        expect(result.message).to eq("Source user identifier can't be blank")
      end
    end

    context 'when source name is nil' do
      let(:source_name) { nil }

      it 'does not update placeholder user name' do
        expect { service.execute }.not_to change { placeholder_user.reload.name }
      end

      it 'does not update source_user source name' do
        expect { service.execute }.not_to change { import_source_user.reload.source_name }
      end

      it 'returns success' do
        expect(service.execute).to be_success
      end
    end

    context 'when source username is nil' do
      let(:source_username) { nil }

      it 'does not update placeholder username' do
        expect { service.execute }.not_to change { placeholder_user.reload.username }
      end

      it 'does not update source_user source username' do
        expect { service.execute }.not_to change { import_source_user.reload.source_username }
      end

      it 'returns success' do
        expect(service.execute).to be_success
      end
    end

    context 'when placeholder user is nil' do
      before do
        import_source_user.placeholder_user = nil
      end

      it 'returns error' do
        result = service.execute

        expect(result).to be_error
        expect(result.message).to eq("Import::SourceUser does not have a placeholder user")
      end
    end
  end
end
