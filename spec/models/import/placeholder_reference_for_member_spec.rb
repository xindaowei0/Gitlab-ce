# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Import::PlaceholderReferenceForMember, feature_category: :importers do
  describe 'associations' do
    it { is_expected.to belong_to(:source_user).class_name('Import::SourceUser') }
    it { is_expected.to belong_to(:namespace) }
    it { is_expected.to belong_to(:group) }
    it { is_expected.to belong_to(:project) }

    it 'is destroyed when source user is destroyed' do
      reference = create(:import_placeholder_reference_for_member)

      expect { reference.source_user.destroy! }.to change { described_class.count }.by(-1)
    end

    it 'is destroyed when namespace is destroyed' do
      reference = create(:import_placeholder_reference_for_member)

      expect { reference.namespace.destroy! }.to change { described_class.count }.by(-1)
    end

    it 'is destroyed when group is destroyed' do
      reference = create(:import_placeholder_reference_for_member, :for_group)

      expect { reference.group.destroy! }.to change { described_class.count }.by(-1)
    end

    it 'is destroyed when project is destroyed' do
      reference = create(:import_placeholder_reference_for_member)

      expect { reference.project.destroy! }.to change { described_class.count }.by(-1)
    end
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:access_level) }
    it { is_expected.to validate_presence_of(:source_user_id) }
    it { is_expected.to validate_presence_of(:namespace_id) }

    describe '#validate_project_or_group_present' do
      let_it_be_with_refind(:reference) { create(:import_placeholder_reference_for_member) }

      it 'is valid when just project is present' do
        expect(reference).to be_valid
      end

      it 'is valid when just group is present' do
        reference.project = nil
        reference.group = create(:group)

        expect(reference).to be_valid
      end

      it 'is invalid when both project and group are blank' do
        reference.project = nil

        expect(reference).to be_invalid
        expect(reference.errors[:base]).to include('one of group_id or project_id must be present')
      end

      it 'is invalid when both project and group are present' do
        reference.group = create(:group)

        expect(reference).to be_invalid
        expect(reference.errors[:base]).to include('one of group_id or project_id must be present')
      end
    end

    describe '#validate_access_level' do
      context 'with a project' do
        let_it_be(:reference) { create(:import_placeholder_reference_for_member) }

        it 'allows valid access levels for ProjectMember' do
          ProjectMember.access_level_roles.each_value do |access_level|
            reference.access_level = access_level

            expect(reference).to be_valid
          end
        end

        it 'does not allow invalid access levels for ProjectMember' do
          reference.access_level = Gitlab::Access::OWNER

          expect(reference).not_to be_valid
          expect(reference.errors[:access_level]).to include('is not included in the list')
        end
      end

      context 'with a group' do
        let_it_be(:reference) { create(:import_placeholder_reference_for_member, :for_group) }

        it 'allows valid access levels for GroupMember' do
          GroupMember.access_level_roles.each_value do |access_level|
            reference.access_level = access_level

            expect(reference).to be_valid
          end
        end

        it 'does not allow invalid access levels for GroupMember' do
          reference.access_level = Gitlab::Access::ADMIN

          expect(reference).not_to be_valid
          expect(reference.errors[:access_level]).to include('is not included in the list')
        end
      end
    end
  end
end
