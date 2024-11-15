# frozen_string_literal: true

RSpec.shared_examples 'organization user creation and validation in service' do
  it 'creates organization_users record from params' do
    organization_ids = user.organization_users.to_a.pluck(:organization_id)
    organization_ids_from_params = organization_users_params.pluck(:organization_id)

    expect(organization_ids).to match_array(organization_ids_from_params)
  end

  context 'when organization param is invalid' do
    let(:params) { base_params.merge(organization_users: [{ organization_id: non_existing_record_id }]) }

    it 'adds invalid organization user error', :aggregate_failures do
      expect(user.valid?).to be(false)
      expect(user.errors.full_messages).to include('Organization users organization must exist')
    end
  end
end

RSpec.shared_examples 'common user build items' do
  it_behaves_like 'organization user creation and validation in service'

  it { is_expected.to be_valid }

  it 'sets the created_by_id' do
    expect(user.created_by_id).to eq(current_user&.id)
  end

  it 'creates personal namespace in the first organization provided' do
    first_organization_id = organization_users_params.first[:organization_id]

    expect(user.namespace.organization.id).to eq(first_organization_id)
  end

  context 'when user_type is provided' do
    context 'when project_bot' do
      before do
        params.merge!({ user_type: :project_bot })
      end

      it { expect(user.project_bot?).to be true }
    end

    context 'when not a project_bot' do
      before do
        params.merge!({ user_type: :alert_bot })
      end

      it { expect(user).to be_human }
    end
  end
end

RSpec.shared_examples_for 'current user not admin build items' do
  it_behaves_like 'organization user creation and validation in service'

  context 'with organization_access_level params' do
    let(:params) { base_params.merge(organization_access_level: 'owner') }

    it 'ignores parameter and use default access level' do
      organization_user_data = user.organization_users.first

      expect(organization_user_data.access_level).to eq('default')
    end
  end

  context 'when "email_confirmation_setting" application setting is set to `hard`' do
    before do
      stub_application_setting_enum('email_confirmation_setting', 'hard')
      stub_application_setting(signup_enabled?: true)
    end

    it 'does not confirm the user' do
      expect(user).not_to be_confirmed
    end
  end

  context 'when "email_confirmation_setting" application setting is set to `off`' do
    before do
      stub_application_setting_enum('email_confirmation_setting', 'off')
      stub_application_setting(signup_enabled?: true)
    end

    it 'confirms the user' do
      expect(user).to be_confirmed
    end
  end

  context 'with allowed params' do
    let(:params) do
      {
        email: 1,
        name: 1,
        password: 1,
        password_automatically_set: 1,
        username: 1,
        user_type: 'project_bot',
        organization_users: organization_users_params
      }
    end

    let(:user_params) { params.except(:organization_users) }

    it 'sets all allowed attributes' do
      expect(User).to receive(:new).with(hash_including(user_params)).and_call_original

      user
    end
  end
end
