# frozen_string_literal: true

RSpec.shared_examples 'protected ref deploy_key access' do
  let_it_be(:described_instance) { described_class.model_name.singular }
  let_it_be(:protected_ref_name) { described_class.module_parent.model_name.singular }
  let_it_be(:project) { create(:project, :in_group) }
  let_it_be(:protected_ref) { create(protected_ref_name, project: project) } # rubocop:disable Rails/SaveBang -- False positive because factory name is dynamic

  describe 'associations' do
    it { is_expected.to belong_to(:deploy_key) }
  end

  describe 'validations' do
    context 'when deploy_key?' do
      context 'when deploy key has write access to the project' do
        let_it_be(:deploy_key) { create(:deploy_keys_project, :write_access, project: project).deploy_key }

        subject(:access_level) do
          build(described_instance, protected_ref_name => protected_ref, deploy_key: deploy_key)
        end

        context "and the deploy key's user is a project member" do
          before_all do
            project.add_guest(deploy_key.user)
          end

          it { is_expected.to be_valid }
        end

        context "and the deploy key's user is not a project member" do
          it 'is not valid', :aggregate_failures do
            is_expected.not_to be_valid
            expect(access_level.errors.full_messages).to include('Deploy key owner is not a project member')
          end
        end
      end

      context 'when deploy key does not have write access to the project' do
        let_it_be(:deploy_key) { create(:deploy_keys_project, :readonly_access, project: project).deploy_key }

        subject(:access_level) do
          build(described_instance, protected_ref_name => protected_ref, deploy_key: deploy_key)
        end

        context "and the deploy key's user is a project member" do
          before_all do
            project.add_guest(deploy_key.user)
          end

          it 'is not valid', :aggregate_failures do
            is_expected.to be_invalid
            expect(access_level.errors.full_messages).to include('Deploy key is not enabled for this project')
          end
        end

        context "and the deploy key's user is not a project member" do
          it 'is not valid', :aggregate_failures do
            is_expected.to be_invalid
            expect(access_level.errors.full_messages).to include('Deploy key is not enabled for this project')
          end
        end
      end

      context 'when deploy_key_id does not exist' do
        subject(:access_level) do
          build(described_instance, protected_ref_name => protected_ref, deploy_key_id: 0)
        end

        it 'is not valid', :aggregate_failures do
          is_expected.to be_invalid
          expect(access_level.errors.full_messages).to contain_exactly("Deploy key can't be blank")
        end
      end

      context 'when a deploy key already added for this protected ref' do
        let_it_be(:deploy_key) { create(:deploy_keys_project, :write_access, project: project).deploy_key }

        before_all do
          project.add_guest(deploy_key.user)
          create(described_instance, protected_ref_name => protected_ref, deploy_key: deploy_key)
        end

        subject(:access_level) do
          build(described_instance, protected_ref_name => protected_ref, deploy_key: deploy_key)
        end

        it 'is not valid', :aggregate_failures do
          is_expected.to be_invalid
          expect(access_level.errors.full_messages).to contain_exactly('Deploy key has already been taken')
        end
      end

      context 'when deploy key is not linked to the project' do
        subject(:access_level) do
          build(described_instance, protected_ref_name => protected_ref, deploy_key: create(:deploy_key))
        end

        it 'is not valid', :aggregate_failures do
          is_expected.to be_invalid
          expect(access_level.errors.full_messages).to include('Deploy key is not enabled for this project')
        end
      end
    end
  end

  describe '#check_access' do
    let_it_be(:user) { create(:user) }
    let_it_be(:deploy_key) { create(:deploy_key, user: user) }
    let_it_be(:deploy_keys_project) do
      create(:deploy_keys_project, :write_access, project: project, deploy_key: deploy_key)
    end

    subject(:perform_access_check) { access_level.check_access(user) }

    context "when this #{described_class.model_name.singular} is tied to a deploy key" do
      let!(:access_level) do
        create(described_instance, :unvalidated, protected_ref_name => protected_ref, deploy_key: deploy_key)
      end

      context 'and user is not a project member' do
        before do
          allow(project).to receive(:public?).and_return(true)
          stub_feature_flags(check_membership_in_protected_ref_access: enable_ff)
        end

        context 'when check_membership_in_protected_ref_access is enabled' do
          let(:enable_ff) { true }

          it 'does check membership' do
            expect(project).to receive(:member?).with(user)

            perform_access_check
          end

          it { is_expected.to eq(false) }

          context 'when user has inherited membership' do
            let!(:inherited_membership) { create(:group_member, group: project.group, user: user) }

            it { is_expected.to eq(true) }
          end
        end

        context 'when check_membership_in_protected_ref_access is disabled' do
          let(:enable_ff) { false }

          it 'does not check membership' do
            expect(project).not_to receive(:member?).with(user)

            perform_access_check
          end
        end
      end

      context 'when the user is a project maintainer' do
        before_all do
          project.add_maintainer(user)
        end

        context 'when the deploy key is among the active keys for this project' do
          it { is_expected.to eq(true) }
        end

        context 'when the deploy key is not among the active keys of this project' do
          before do
            deploy_keys_project.update!(can_push: false)
          end

          after do
            deploy_keys_project.update!(can_push: true)
          end

          it { is_expected.to eq(false) }
        end

        context 'when user cannot access the project' do
          before do
            allow(user).to receive(:can?).with(:read_project, project).and_return(false)
          end

          it { is_expected.to eq(false) }
        end

        context 'when deploy key does not belong to the user' do
          let_it_be(:deploy_key) do
            create(:deploy_keys_project, :write_access, project: project).deploy_key
          end

          it { is_expected.to eq(false) }
        end
      end

      context 'when user is nil' do
        let(:user) { nil }

        it { is_expected.to eq(false) }
      end
    end
  end

  describe '#type' do
    subject { access_level.type }

    context 'when deploy_key is present and deploy_key_id is nil' do
      let(:access_level) { build(described_instance, deploy_key: build(:deploy_key)) }

      it { is_expected.to eq(:deploy_key) }
    end

    context 'when deploy_key_id is present and deploy_key is nil' do
      let(:access_level) { build(described_instance, deploy_key_id: 0) }

      it { is_expected.to eq(:deploy_key) }
    end
  end

  describe '#humanize' do
    subject { access_level.humanize }

    context 'when deploy_key is present' do
      let(:deploy_key) { build(:deploy_key) }
      let(:access_level) { build(described_instance, deploy_key: deploy_key) }

      it { is_expected.to eq(deploy_key.title) }
    end

    context 'when deploy_key_id is present and deploy_key is nil' do
      let(:access_level) { build(described_instance, deploy_key_id: 0) }

      it { is_expected.to eq('Deploy key') }
    end
  end
end
