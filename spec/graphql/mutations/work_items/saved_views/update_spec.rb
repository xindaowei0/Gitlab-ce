# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mutations::WorkItems::SavedViews::Update, feature_category: :portfolio_management do
  include GraphqlHelpers

  let_it_be(:current_user) { create(:user) }
  let_it_be(:project) { create(:project) }
  let_it_be(:saved_view) { create(:saved_view, namespace: project.project_namespace, name: 'Saved View Name') }

  let(:arguments) { { id: saved_view.to_gid, name: 'Another Saved View Name' } }

  subject(:mutation) { described_class.new(object: nil, context: query_context, field: nil) }

  specify { expect(described_class).to require_graphql_authorizations(:update_saved_view) }

  context 'when the user is not logged in' do
    let(:current_user) { nil }

    it 'raises an appropriate error' do
      expect { mutation.resolve(**arguments) }.to raise_error(Gitlab::Graphql::Errors::ResourceNotAvailable)
    end
  end

  context 'when the user does not have permission' do
    it 'raises an appropriate error' do
      expect { mutation.resolve(**arguments) }.to raise_error(Gitlab::Graphql::Errors::ResourceNotAvailable)
    end
  end

  context 'when the user has permission' do
    before_all do
      project.add_planner(current_user)
    end

    context 'when the update is successful' do
      it 'updates the saved view name' do
        result = mutation.resolve(**arguments)

        expect(result[:errors]).to be_empty
        expect(saved_view.reload.name).to eq('Another Saved View Name')
      end
    end

    context 'when the update fails' do
      let(:arguments) { { id: saved_view.to_gid, name: '' } }

      it 'returns errors and does not update the saved view' do
        saved_view.reload
        original_name = saved_view.name

        result = mutation.resolve(**arguments)

        expect(result[:saved_view]).to be_nil
        expect(result[:errors]).to be_present
        expect(saved_view.reload.name).to eq(original_name)
      end
    end

    context 'with all optional arguments' do
      let_it_be(:author_saved_view) do
        create(:saved_view,
          namespace: project.project_namespace,
          author: current_user,
          name: 'Author View',
          private: false
        )
      end

      let(:arguments) do
        {
          id: author_saved_view.to_gid,
          name: 'Updated Name',
          description: 'Updated Description',
          filters: { assignee_usernames: [current_user.username] },
          display_settings: { hiddenMetadataKeys: %w[assignee labels] },
          sort: 'created_asc',
          private: true
        }
      end

      it 'updates all provided fields' do
        result = mutation.resolve(**arguments)

        expect(result[:errors]).to be_empty

        updated_view = author_saved_view.reload
        expect(updated_view.name).to eq('Updated Name')
        expect(updated_view.description).to eq('Updated Description')
        expect(updated_view.filter_data).to eq({ 'assignee_ids' => [current_user.id] })
        expect(updated_view.display_settings).to eq({ 'hiddenMetadataKeys' => %w[assignee labels] })
        expect(updated_view.sort).to eq('created_asc')
        expect(updated_view.private).to be(true)
      end
    end

    context 'when updating visibility' do
      let_it_be(:private_view) do
        create(:saved_view,
          namespace: project.project_namespace,
          author: current_user,
          private: true
        )
      end

      it 'allows author to change from private to public' do
        result = mutation.resolve(id: private_view.to_gid, private: false)

        expect(result[:errors]).to be_empty
        expect(private_view.reload.private).to be(false)
      end

      it 'allows author to change from public to private' do
        public_view = create(:saved_view,
          namespace: project.project_namespace,
          author: current_user,
          private: false
        )

        result = mutation.resolve(id: public_view.to_gid, private: true)

        expect(result[:errors]).to be_empty
        expect(public_view.reload.private).to be(true)
      end
    end

    context 'when updating individual fields' do
      let_it_be(:individual_field_view) do
        create(:saved_view,
          namespace: project.project_namespace,
          author: current_user,
          name: 'Field Test View',
          description: 'Field Test Description',
          private: false
        )
      end

      it 'updates only the name' do
        result = mutation.resolve(id: individual_field_view.to_gid, name: 'New Name')

        expect(result[:errors]).to be_empty

        updated_view = individual_field_view.reload
        expect(updated_view.name).to eq('New Name')
        expect(updated_view.description).to eq('Field Test Description')
      end

      it 'updates only the description' do
        result = mutation.resolve(id: individual_field_view.to_gid, description: 'New Description')

        expect(result[:errors]).to be_empty

        updated_view = individual_field_view.reload
        expect(updated_view.description).to eq('New Description')
        expect(updated_view.name).to eq('Field Test View')
      end

      it 'updates only the filters' do
        filters = { assignee_usernames: [current_user.username] }
        result = mutation.resolve(id: individual_field_view.to_gid, filters: filters)

        expect(result[:errors]).to be_empty
        expect(individual_field_view.reload.filter_data).to eq({ 'assignee_ids' => [current_user.id] })
      end

      it 'updates only the display settings' do
        display_settings = { hiddenMetadataKeys: %w[assignee labels milestone] }
        result = mutation.resolve(id: individual_field_view.to_gid, display_settings: display_settings)

        expect(result[:errors]).to be_empty
        expect(individual_field_view.reload.display_settings).to eq(
          { 'hiddenMetadataKeys' => %w[assignee labels milestone] }
        )
      end

      it 'updates only the sort' do
        result = mutation.resolve(id: individual_field_view.to_gid, sort: 'updated_desc')

        expect(result[:errors]).to be_empty
        expect(individual_field_view.reload.sort).to eq('updated_desc')
      end

      it 'updates only the private flag' do
        result = mutation.resolve(id: individual_field_view.to_gid, private: true)

        expect(result[:errors]).to be_empty
        expect(individual_field_view.reload.private).to be(true)
      end
    end

    context 'with spam checking' do
      before do
        allow(mutation).to receive(:check_spam_action_response!)
      end

      it 'checks for spam on successful update' do
        mutation.resolve(**arguments)

        expect(mutation).to have_received(:check_spam_action_response!).with(saved_view)
      end
    end
  end

  context 'when saved view does not exist' do
    let(:arguments) { { id: "gid://gitlab/WorkItems::SavedViews::SavedView/#{non_existing_record_id}" } }

    before_all do
      project.add_planner(current_user)
    end

    it 'raises an appropriate error' do
      expect { mutation.resolve(**arguments) }.to raise_error(Gitlab::Graphql::Errors::ResourceNotAvailable)
    end
  end

  context 'when saved view belongs to a different namespace' do
    let_it_be(:other_project) { create(:project) }
    let_it_be(:other_saved_view) { create(:saved_view, namespace: other_project.project_namespace) }
    let(:arguments) { { id: other_saved_view.to_gid, name: 'New Name' } }

    before_all do
      project.add_planner(current_user)
    end

    it 'raises an appropriate error' do
      expect { mutation.resolve(**arguments) }.to raise_error(Gitlab::Graphql::Errors::ResourceNotAvailable)
    end
  end
end
