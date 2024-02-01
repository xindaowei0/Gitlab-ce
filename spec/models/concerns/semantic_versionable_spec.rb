# frozen_string_literal: true

require 'spec_helper'

RSpec.describe SemanticVersionable, feature_category: :mlops do
  using RSpec::Parameterized::TableSyntax

  let(:model_class) do
    Class.new(ActiveRecord::Base) do
      include SemanticVersionable
      semantic_versionable_column :version

      # we need a table for the dummy class to operate
      self.table_name = 'ml_model_versions'

      attr_accessor :version, :major, :minor, :patch, :prerelease
    end
  end

  describe '.semantic_versionable_column' do
    it 'assigns the column name value' do
      model_class.semantic_versionable_column('some_column_name')
      expect(model_class.semantic_versionable_column_name).to eq 'some_column_name'
    end
  end

  describe '.semantic_version_required' do
    it 'assigns the given value' do
      model_class.semantic_version_required(false)
      expect(model_class.require_semantic_version).to be false
    end

    it 'defaults to true' do
      expect(model_class.require_semantic_version).to be true
    end
  end

  describe 'semver validation' do
    let(:model_instance) { model_class.new }

    it 'validates when a valid semver is supplied' do
      model_instance.version = '1.2.3'
      expect(model_instance.valid?).to be true
    end

    it 'fails validation when an invalid version is supplied' do
      model_instance.version = '123'
      expect(model_instance.valid?).to be false
      expect(model_instance.errors.first.attribute).to eq(:version)
      expect(model_instance.errors.first.type).to eq('must be in semver format')
    end

    it 'does not validate if the validation is disabled' do
      model_class.semantic_version_required(false)
      model_instance.version = '123'
      expect(model_instance.valid?).to be true
    end
  end

  describe '#parse_semver' do
    let(:model_instance) { model_class.new(version: version) }

    where(:version, :valid, :major, :minor, :patch, :prerelease) do
      '1'             | false | nil | nil | nil | nil
      '1.2'           | false | nil | nil | nil | nil
      '1.2.3'         | true  | 1   | 2   | 3   | nil
      '1.2.3-beta'    | true  | 1   | 2   | 3   | 'beta'
      '1.2.3.beta'    | false | nil | nil | nil | nil
    end
    with_them do
      it do
        model_instance.parse_semver
        expect(model_instance.valid?).to be valid
        expect(model_instance.major).to be major
        expect(model_instance.minor).to be minor
        expect(model_instance.patch).to be patch
        expect(model_instance.prerelease).to eq prerelease
      end
    end
  end
end
