# frozen_string_literal: true

require "spec_helper"

RSpec.describe Types::Namespaces::LinkPaths::ProjectNamespaceLinksType, feature_category: :shared do
  include GraphqlHelpers
  using RSpec::Parameterized::TableSyntax

  let_it_be(:user) { create(:user) }

  subject(:type) { described_class.resolve_type(namespace, {}) }

  it_behaves_like "expose all link paths fields for the namespace"

  context "when fetching public project" do
    let_it_be(:group) { create(:group, :public, id: 1, path: "testing-group") }
    let_it_be(:namespace) do
      create(
        :project,
        :public,
        id: 1,
        path: "testing-project",
        group: group
      ).project_namespace
    end

    it_behaves_like "common namespace link paths values"

    where(:field, :value) do
      :issues_list | "/testing-group/testing-project/-/issues"
      :labels_manage | "/testing-group/testing-project/-/labels"
      :new_project | "/projects/new?namespace_id=1"
      :new_comment_template | "/-/profile/comment_templates"
    end

    with_them do
      it "expects to return the right value" do
        expect(resolve_field(field, namespace, current_user: user)).to eq(value)
      end
    end
  end

  context "when fetching private project" do
    let_it_be(:group) { create(:group, :private, id: 1, path: "testing-group") }
    let_it_be(:namespace) do
      create(
        :project,
        :private,
        id: 1,
        path: "testing-project",
        group: group
      ).project_namespace
    end

    it_behaves_like "common namespace link paths values"

    where(:field, :value) do
      :issues_list | "/testing-group/testing-project/-/issues"
      :labels_manage | "/testing-group/testing-project/-/labels"
      :new_project | "/projects/new?namespace_id=1"
      :new_comment_template | "/-/profile/comment_templates"
    end

    with_them do
      it "expects to return the right value" do
        expect(resolve_field(field, namespace, current_user: user)).to eq(value)
      end
    end
  end
end
