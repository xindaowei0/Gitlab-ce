# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::Projects::ProjectInterface, feature_category: :groups_and_projects do
  it 'has the correct name' do
    expect(described_class.graphql_name).to eq('ProjectInterface')
  end

  it 'has the expected fields' do
    expected_fields = %w[id name name_with_namespace description web_url avatar_url]

    expect(described_class).to include_graphql_fields(*expected_fields)
  end

  specify { expect(described_class).to expose_permissions_using(Types::PermissionTypes::Project) }

  describe ".resolve_type" do
    using RSpec::Parameterized::TableSyntax

    where(:read_project, :read_project_metadata, :resolved_type) do
      false | false | ::Types::ProjectType
      true  | false | ::Types::ProjectType
      false | true  | ::Types::Projects::ProjectMetadataType
      true  | true  | ::Types::ProjectType
    end

    with_them do
      let_it_be(:user) { create(:user) }
      let_it_be(:project) { create(:project) }

      subject { described_class.resolve_type(project, { current_user: user }) }

      before do
        allow(user).to receive(:can?).and_call_original
        allow(user).to receive(:can?).with(:read_project, project).and_return(read_project)
        allow(user).to receive(:can?).with(:read_project_metadata, project).and_return(read_project_metadata)
      end

      it { is_expected.to eq resolved_type }
    end
  end

  it "defines ProjectMetadataType as one of it's orphan types" do
    expect(described_class.orphan_types).to include(Types::Projects::ProjectMetadataType)
  end
end
