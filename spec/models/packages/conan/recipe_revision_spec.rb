# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Conan::RecipeRevision, type: :model, feature_category: :package_registry do
  describe 'associations' do
    it 'belongs to package' do
      is_expected.to belong_to(:package).class_name('Packages::Conan::Package').inverse_of(:conan_recipe_revisions)
    end

    it { is_expected.to belong_to(:project) }

    it 'has many conan_package_references' do
      is_expected.to have_many(:conan_package_references).inverse_of(:recipe_revision)
        .class_name('Packages::Conan::PackageReference')
    end

    it 'has many file_metadata' do
      is_expected.to have_many(:file_metadata).inverse_of(:recipe_revision)
        .class_name('Packages::Conan::FileMetadatum')
    end
  end

  describe 'validations' do
    subject(:recipe_revision) { build(:conan_recipe_revision) }

    it { is_expected.to validate_presence_of(:package) }
    it { is_expected.to validate_presence_of(:project) }
    it { is_expected.to validate_presence_of(:revision) }

    it 'has unique revision scoped to package_id' do
      # ignore case, same revision string with different case are converted to same hexa binary
      is_expected.to validate_uniqueness_of(:revision).scoped_to(:package_id).case_insensitive
    end

    context 'when validating hex format and length' do
      it 'is valid with a 32-character MD5 hex string' do
        recipe_revision.revision = OpenSSL::Digest.hexdigest('MD5', 'test string')
        expect(recipe_revision).to be_valid
      end

      it 'is valid with a 40-character SHA-1 hex string' do
        recipe_revision.revision = OpenSSL::Digest.hexdigest('SHA1', 'test string')
        expect(recipe_revision).to be_valid
      end

      it 'is invalid with non-hex characters' do
        recipe_revision.revision = 'df28fd816be3a119de5ce4d374436b2g'
        expect(recipe_revision).not_to be_valid
        expect(recipe_revision.errors[:revision]).to include('is invalid')
      end

      it 'is invalid with incorrect length' do
        recipe_revision.revision = 'a' * 41
        expect(recipe_revision).not_to be_valid
        expect(recipe_revision.errors[:revision]).to include('is invalid')
      end
    end
  end
end
