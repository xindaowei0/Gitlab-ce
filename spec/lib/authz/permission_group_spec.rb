# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Authz::PermissionGroup, feature_category: :permissions do
  it_behaves_like 'yaml loadable' do
    let(:definition_name) { :update_wiki }
  end

  describe 'instance methods' do
    let(:definition) do
      {
        name: 'test_group',
        description: 'Test group description',
        permissions: %w[read_project write_project],
        include: []
      }
    end

    let(:permission_group) { described_class.new(definition, 'definition.yml') }

    describe '#name' do
      it 'returns the group name' do
        expect(permission_group.name).to eq('test_group')
      end
    end

    describe '#description' do
      it 'returns the group description' do
        expect(permission_group.description).to eq('Test group description')
      end
    end

    describe '#permissions' do
      it 'returns sorted unique permissions as symbols' do
        expect(permission_group.permissions).to match_array([:read_project, :write_project])
      end
    end
  end
end
