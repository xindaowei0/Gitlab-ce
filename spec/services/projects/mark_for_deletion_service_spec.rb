# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Projects::MarkForDeletionService, feature_category: :groups_and_projects do
  let(:user) { create(:user, :with_namespace) }
  let(:marked_for_deletion_at) { nil }
  let!(:project) do
    create(:project,
      :repository,
      namespace: user.namespace,
      marked_for_deletion_at: marked_for_deletion_at)
  end

  let(:original_project_path) { project.path }
  let(:original_project_name) { project.name }

  context 'when marking project for deletion' do
    subject(:execute) { described_class.new(project, user).execute }

    it 'marks project as archived and marked for deletion', :aggregate_failures do
      expect(Namespaces::ScheduleAggregationWorker).to receive(:perform_async)
       .with(project.namespace_id).and_call_original
      expect(execute[:status]).to eq(:success)
      expect(Project.unscoped.all).to include(project)
      expect(project.archived).to be(true)
      expect(project.marked_for_deletion_at).not_to be_nil
      expect(project.deleting_user).to eq(user)
    end

    it 'renames project name' do
      expect { execute }.to change {
        project.name
      }.from(original_project_name).to("#{original_project_name}-deleted-#{project.id}")
    end

    it 'renames project path' do
      expect { execute }.to change {
        project.path
      }.from(original_project_path).to("#{original_project_path}-deleted-#{project.id}")
    end
  end

  context 'when marking project for deletion once again', :aggregate_failures do
    let(:marked_for_deletion_at) { 2.days.ago }

    it 'does not change original date', :freeze_time do
      result = described_class.new(project, user).execute

      expect(result[:status]).to eq(:success)
      expect(project.marked_for_deletion_at).to eq(marked_for_deletion_at.to_date)
    end
  end

  describe "#project_update_service_params" do
    subject(:service) { described_class.new(project, user) }

    let(:expected_params) do
      {
        marked_for_deletion_at: Time.current,
        archived: true,
        deleting_user: user,
        name: "#{original_project_name}-deleted-#{project.id}",
        path: "#{original_project_path}-deleted-#{project.id}"
      }
    end

    it "creates the params for project update service", :freeze_time do
      project_update_service_params = service.send(:project_update_service_params)

      expect(project_update_service_params).to match(a_hash_including(expected_params))
    end
  end
end
