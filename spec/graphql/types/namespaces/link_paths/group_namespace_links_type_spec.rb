# frozen_string_literal: true

require "spec_helper"

RSpec.describe Types::Namespaces::LinkPaths::GroupNamespaceLinksType, feature_category: :shared do
  include GraphqlHelpers
  using RSpec::Parameterized::TableSyntax

  let_it_be(:user) { create(:user) }

  it_behaves_like "expose all link paths fields for the namespace"

  context "when fetching public group" do
    let_it_be(:namespace) { create(:group, :public, id: 1, path: "testing-group") }

    it_behaves_like "common namespace link paths values"

    where(:field, :value) do
      :issues_list | "/groups/testing-group/-/issues"
      :labels_manage | "/groups/testing-group/-/labels"
      :new_project | "/projects/new?namespace_id=1"
      :new_comment_template | "/-/profile/comment_templates"
    end

    with_them do
      it "expects to return the right value" do
        expect(resolve_field(field, namespace, current_user: user)).to eq(value)
      end
    end
  end

  context "when fetching private group" do
    let_it_be(:namespace) { create(:group, :private, id: 1, path: "testing-group") }

    it_behaves_like "common namespace link paths values"

    where(:field, :value) do
      :issues_list | "/groups/testing-group/-/issues"
      :labels_manage | "/groups/testing-group/-/labels"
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
