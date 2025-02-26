# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Conan::PackageRevision, type: :model, feature_category: :package_registry do
  describe 'associations' do
    it 'belongs to package' do
      is_expected.to belong_to(:package).class_name('Packages::Conan::Package').inverse_of(:conan_package_revisions)
    end

    it 'belongs to package_reference' do
      is_expected.to belong_to(:package_reference).class_name('Packages::Conan::PackageReference')
        .inverse_of(:package_revisions)
    end

    it { is_expected.to belong_to(:project) }

    it 'has many file_metadata' do
      is_expected.to have_many(:file_metadata).inverse_of(:package_revision)
        .class_name('Packages::Conan::FileMetadatum')
    end
  end

  describe 'validations' do
    subject(:package_revision) { build(:conan_package_revision) }

    it { is_expected.to validate_presence_of(:package) }
    it { is_expected.to validate_presence_of(:package_reference) }
    it { is_expected.to validate_presence_of(:project) }
    it { is_expected.to validate_presence_of(:revision) }

    it 'has unique revision scoped to package_id and package_reference_id' do
      # ignore case, same revision string with different case are converted to same hexa binary
      is_expected.to validate_uniqueness_of(:revision).scoped_to([:package_id, :package_reference_id]).case_insensitive
    end

    context 'when validating hex format and length' do
      it 'is valid with a 32-character MD5 hex string' do
        package_revision.revision = OpenSSL::Digest.hexdigest('MD5', 'test string')
        expect(package_revision).to be_valid
      end

      it 'is valid with a 40-character SHA-1 hex string' do
        package_revision.revision = OpenSSL::Digest.hexdigest('SHA1', 'test string')
        expect(package_revision).to be_valid
      end

      it 'is invalid with non-hex characters' do
        package_revision.revision = 'df28fd816be3a119de5ce4d374436b2g'
        expect(package_revision).not_to be_valid
        expect(package_revision.errors[:revision]).to include('is invalid')
      end

      it 'is invalid with incorrect length' do
        package_revision.revision = 'a' * 41
        expect(package_revision).not_to be_valid
        expect(package_revision.errors[:revision]).to include('is invalid')
      end
    end
  end
end
