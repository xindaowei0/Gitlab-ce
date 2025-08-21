# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Security::ProjectTrackedContext, feature_category: :vulnerability_management do
  let_it_be(:project) { create(:project) }

  describe 'associations' do
    it { is_expected.to belong_to(:project) }
  end

  describe 'validations' do
    subject { build(:security_project_tracked_context, project: project) }

    it { is_expected.to validate_presence_of(:context_name) }
    it { is_expected.to validate_presence_of(:context_type) }
    it { is_expected.to validate_length_of(:context_name).is_at_most(150) }
    it { is_expected.to validate_uniqueness_of(:context_name).scoped_to([:project_id, :context_type]) }

    describe 'tracked_refs_limit' do
      it 'allows up to MAX_TRACKED_REFS_PER_PROJECT tracked refs' do
        create_list(:security_project_tracked_context, described_class::MAX_TRACKED_REFS_PER_PROJECT - 1,
          project: project, tracked: true)

        ref = build(:security_project_tracked_context, project: project, tracked: true)
        expect(ref).to be_valid
      end

      it 'prevents exceeding MAX_TRACKED_REFS_PER_PROJECT tracked refs' do
        create_list(:security_project_tracked_context, described_class::MAX_TRACKED_REFS_PER_PROJECT,
          project: project, tracked: true)

        ref = build(:security_project_tracked_context, project: project, tracked: true)
        expect(ref).not_to be_valid
        expect(ref.errors[:tracked]).to include(
          "cannot exceed #{described_class::MAX_TRACKED_REFS_PER_PROJECT} tracked refs per project"
        )
      end

      it 'allows unlimited untracked refs' do
        # rubocop:disable FactoryBot/ExcessiveCreateList -- Limit is 15
        create_list(:security_project_tracked_context, 20, project: project, tracked: false)
        # rubocop:enable FactoryBot/ExcessiveCreateList

        ref = build(:security_project_tracked_context, project: project, tracked: false)
        expect(ref).to be_valid
      end
    end

    describe 'default_ref_cannot_be_untracked' do
      it 'prevents default refs from being untracked' do
        ref = build(:security_project_tracked_context, project: project, is_default: true, tracked: false)
        expect(ref).not_to be_valid
        expect(ref.errors[:tracked]).to include('default ref must be tracked')
      end

      it 'allows default refs to be tracked' do
        ref = build(:security_project_tracked_context, project: project, is_default: true, tracked: true)
        expect(ref).to be_valid
      end

      it 'allows non-default refs to be untracked' do
        ref = build(:security_project_tracked_context, project: project, is_default: false, tracked: false)
        expect(ref).to be_valid
      end
    end
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:context_type).with_values(branch: 1, tag: 2) }
  end

  describe 'scopes' do
    let_it_be(:tracked_ref) { create(:security_project_tracked_context, project: project, tracked: true) }
    let_it_be(:untracked_ref) { create(:security_project_tracked_context, project: project, tracked: false) }
    let_it_be(:default_ref) { create(:security_project_tracked_context, project: project, is_default: true) }
    let_it_be(:other_project_ref) { create(:security_project_tracked_context, tracked: true) }

    describe '.tracked' do
      it 'returns only tracked refs' do
        expect(described_class.tracked).to contain_exactly(tracked_ref, default_ref)
      end
    end

    describe '.for_project' do
      it 'returns refs for the specified project' do
        expect(described_class.for_project(project.id)).to contain_exactly(tracked_ref, untracked_ref, default_ref)
      end
    end

    describe '.default_refs' do
      it 'returns only default refs' do
        expect(described_class.default_refs).to contain_exactly(default_ref)
      end
    end
  end
end
