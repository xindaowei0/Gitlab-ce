# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::LegacyGithubImport::UserFormatter, feature_category: :importers do
  let_it_be(:project) { create(:project, import_type: 'gitea') }
  let(:client) { double }
  let(:gitea_hostname) { 'https://gitea.com' }
  let(:gitea_user) { { id: 123456, login: 'octocat', full_name: 'Git Tea', email: 'user@email.com' } }
  let(:ghost_user) { { id: -1, login: 'Ghost' } }

  subject(:user) { described_class.new(client, gitea_user, project) }

  before do
    allow(client).to receive(:host).and_return(gitea_hostname)
  end

  describe '#gitlab_id' do
    context 'when the user exists on Gitea' do
      before do
        allow(client).to receive(:user).and_return(gitea_user)
      end

      context 'when a placeholder user does not exist for the id from Gitea' do
        it 'creates a new source user' do
          expect { user.gitlab_id }.to change { Import::SourceUser.count }.from(0).to(1)
        end

        it 'returns a new placeholder user id' do
          expect(user.gitlab_id).not_to be_nil
          expect(User.find(user.gitlab_id).user_type).to eq('placeholder')
        end
      end

      context 'when a placeholder user exists for the id from Gitea' do
        let!(:source_user) do
          create(
            :import_source_user,
            source_user_identifier: gitea_user[:id],
            source_hostname: gitea_hostname,
            import_type: project.import_type,
            namespace: project.root_ancestor
          )
        end

        it 'returns the existing placeholder user id' do
          expect(user.gitlab_id).to eq(source_user.placeholder_user_id)
        end
      end

      context 'when a placeholder has already been reassigned to a real user' do
        let!(:source_user) do
          create(
            :import_source_user,
            :completed,
            source_user_identifier: gitea_user[:id],
            source_hostname: gitea_hostname,
            import_type: project.import_type,
            namespace: project.root_ancestor
          )
        end

        it 'returns the reassigned user id' do
          expect(user.gitlab_id).to eq(source_user.reassign_to_user_id)
        end
      end

      shared_examples 'when user contribution mapping is disabled' do
        before do
          allow(client).to receive(:user).and_return(gitea_user)
        end

        it 'returns GitLab user id when user confirmed primary email matches GitHub email' do
          gl_user = create(:user, email: gitea_user[:email])

          expect(user.gitlab_id).to eq gl_user.id
        end

        it 'returns GitLab user id when user unconfirmed primary email matches GitHub email' do
          gl_user = create(:user, :unconfirmed, email: gitea_user[:email])

          expect(user.gitlab_id).to eq gl_user.id
        end

        it 'returns GitLab user id when user confirmed secondary email matches GitHub email' do
          gl_user = create(:user, email: 'johndoe@example.com')
          create(:email, :confirmed, user: gl_user, email: gitea_user[:email])

          expect(user.gitlab_id).to eq gl_user.id
        end

        it 'returns nil when user unconfirmed secondary email matches GitHub email' do
          gl_user = create(:user, email: 'johndoe@example.com')
          create(:email, user: gl_user, email: gitea_user[:email])

          expect(user.gitlab_id).to be_nil
        end
      end

      it_behaves_like 'when user contribution mapping is disabled' do
        before do
          stub_feature_flags(importer_user_mapping: false)
        end
      end

      it_behaves_like 'when user contribution mapping is disabled' do
        before do
          stub_feature_flags(gitea_user_mapping: false)
        end
      end
    end

    context 'when the user has been deleted on Gitea' do
      subject(:user) { described_class.new(client, ghost_user, project) }

      it 'returns nil' do
        expect(user.gitlab_id).to be_nil
      end

      it 'does not create a placeholder user for ghost users' do
        expect { user.gitlab_id }.not_to change { Import::SourceUser.count }.from(0)
        expect { user.gitlab_id }.not_to change { User.where(user_type: :placeholder).count }.from(0)
      end

      shared_examples 'and improved user mapping is disabled' do
        before do
          allow(client).to receive(:user).and_return(ghost_user)
        end

        it 'returns nil' do
          expect(user.gitlab_id).to be_nil
        end
      end

      it_behaves_like 'and improved user mapping is disabled' do
        before do
          stub_feature_flags(importer_user_mapping: false)
        end
      end

      it_behaves_like 'and improved user mapping is disabled' do
        before do
          stub_feature_flags(gitea_user_mapping: false)
        end
      end
    end
  end

  describe '#source_user', :aggregate_failures do
    context 'when the user exists on Gitea' do
      before do
        allow(client).to receive(:user).and_return(gitea_user)
      end

      context 'and a source user does not exist' do
        it 'creates and returns new source user' do
          expect { user.source_user }.to change { Import::SourceUser.count }.from(0).to(1)
          expect(user.source_user.class).to eq(Import::SourceUser)
        end
      end

      context 'and a source user already exists' do
        let!(:source_user) do
          create(
            :import_source_user,
            source_user_identifier: gitea_user[:id],
            source_hostname: gitea_hostname,
            import_type: project.import_type,
            namespace: project.root_ancestor
          )
        end

        it 'returns the existing source user' do
          expect(user.source_user.id).to eq(source_user.id)
        end
      end
    end

    context 'when the source user has been deleted on gitea' do
      subject(:user) { described_class.new(client, ghost_user, project) }

      it 'returns nil' do
        expect(user.source_user).to be_nil
      end
    end

    shared_examples 'when user contribution mapping is disabled' do
      before do
        allow(client).to receive(:user).and_return(gitea_user)
      end

      it 'returns nil' do
        expect(user.source_user).to be_nil
      end
    end

    it_behaves_like 'when user contribution mapping is disabled' do
      before do
        stub_feature_flags(importer_user_mapping: false)
      end
    end

    it_behaves_like 'when user contribution mapping is disabled' do
      before do
        stub_feature_flags(gitea_user_mapping: false)
      end
    end
  end
end
