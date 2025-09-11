# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'getting a WorkItem description template and content', feature_category: :groups_and_projects do
  include GraphqlHelpers

  let_it_be(:current_user) { create(:user) }
  let_it_be(:group) do
    create(:group).tap do |g|
      g.add_owner(current_user)
    end
  end

  let_it_be(:template_files) do
    {
      ".gitlab/issue_templates/project_issues_template_a.md" => "project_issues_template_a content",
      ".gitlab/issue_templates/project_issues_template_b.md" => "project_issues_template_b content"
    }
  end

  let_it_be(:project) { create(:project, :custom_repo, files: template_files, group: group) }

  let(:expected_graphql_data) { graphql_data['workItemDescriptionTemplateContent'] }

  context 'with expected arguments' do
    let(:query) do
      graphql_query_for(:workItemDescriptionTemplateContent,
        { templateContentInput: { projectId: project.id, name: "project_issues_template_a" } })
    end

    it 'returns the expected values for the template being queried' do
      post_graphql(query, current_user: current_user)

      expect(expected_graphql_data["projectId"]).to eq(project.id)
      expect(expected_graphql_data["name"]).to eq("project_issues_template_a")
      expect(expected_graphql_data["category"]).to be_nil
      expect(expected_graphql_data["content"]).to eq("project_issues_template_a content")

      expect(response).to have_gitlab_http_status(:ok)
      expect(graphql_errors).to be_nil
    end
  end

  context 'when user does not have access to the project' do
    let_it_be(:unauthorized_user) { create(:user) }
    let(:query) do
      graphql_query_for(:workItemDescriptionTemplateContent,
        { templateContentInput: { projectId: project.id, name: "project_issues_template_a" } })
    end

    it 'does not retrieve the template' do
      post_graphql(query, current_user: unauthorized_user)

      expect(expected_graphql_data).to be_nil
    end
  end

  context 'with a group_id that does not exist' do
    let(:query) do
      graphql_query_for(:workItemDescriptionTemplateContent,
        { templateContentInput: { projectId: -1, name: "project_issues_template_a" } })
    end

    it 'does not retrieve the template' do
      post_graphql(query, current_user: current_user)

      expect(expected_graphql_data).to be_nil
    end
  end

  context 'with a template name that does not exist' do
    let(:query) do
      graphql_query_for(:workItemDescriptionTemplateContent,
        { templateContentInput: { projectId: project.id, name: "missing template" } })
    end

    it 'does not retrieve the template' do
      post_graphql(query, current_user: current_user)

      expect(expected_graphql_data).to be_nil
    end
  end

  context 'when two templates from different projects have identical names' do
    let(:query) do
      graphql_query_for(:workItemDescriptionTemplateContent,
        { templateContentInput: { projectId: project.id, name: "project_issues_template_a" } })
    end

    let_it_be(:group_default_template_files) do
      {
        ".gitlab/issue_templates/project_issues_template_a.md" => "group default content"
      }
    end

    let_it_be(:group_default_template_project) do
      create(:project, :custom_repo, files: group_default_template_files, group: group)
    end

    before do
      group.file_template_project_id = group_default_template_project.id
    end

    it 'returns the template from the specified project' do
      post_graphql(query, current_user: current_user)

      expect(expected_graphql_data["projectId"]).to eq(project.id)
      expect(expected_graphql_data["name"]).to eq("project_issues_template_a")
      expect(expected_graphql_data["category"]).to be_nil
      expect(expected_graphql_data["content"]).to eq("project_issues_template_a content")

      expect(response).to have_gitlab_http_status(:ok)
      expect(graphql_errors).to be_nil
    end
  end

  context 'when the user does not have explicit access to the project of the template' do
    let_it_be(:group) { create(:group, :private) }
    let_it_be(:subgroup) { create(:group, :private, parent: group) }

    let_it_be(:without_explicit_access_project) do
      create(:project,
        :private,
        :custom_repo,
        files: { ".gitlab/issue_templates/without_explicit_access_template.md" => "some content" },
        group: subgroup)
    end

    context 'when the project is set as the instance level template repository' do
      before do
        stub_application_setting(file_template_project: without_explicit_access_project)
        stub_licensed_features(custom_file_templates: true)
      end

      let(:query) do
        graphql_query_for(:workItemDescriptionTemplateContent,
          { templateContentInput: {
            projectId: without_explicit_access_project.id,
            name: "without_explicit_access_template"
          } })
      end

      it 'allows the user to read the template' do
        post_graphql(query, current_user: current_user)

        expect(expected_graphql_data["projectId"]).to eq(without_explicit_access_project.id)
        expect(expected_graphql_data["name"]).to eq("without_explicit_access_template")
        expect(expected_graphql_data["content"]).to eq("some content")

        expect(response).to have_gitlab_http_status(:ok)
        expect(graphql_errors).to be_nil
      end
    end

    context 'when from_namespace is passed' do
      def query_with_from_namespace(from_namespace)
        graphql_query_for(:workItemDescriptionTemplateContent,
          { templateContentInput: {
            projectId: without_explicit_access_project.id,
            name: "without_explicit_access_template",
            from_namespace: from_namespace.full_path
          } })
      end

      let_it_be(:project_with_access) { create(:project, developers: current_user, group: subgroup) }

      context "when no ancestor of from_namespace has the template repository project as the template's project" do
        it 'does not allow the user to read the template' do
          post_graphql(query_with_from_namespace(project_with_access), current_user: current_user)

          expect(expected_graphql_data).to be_nil
        end
      end

      context "when any ancestor of from_namespace has the template repository project as the template's project" do
        before do
          group.update_columns(file_template_project_id: without_explicit_access_project.id)
        end

        context 'when the user has access to from_namespace' do
          it 'allows the user to read the template' do
            post_graphql(query_with_from_namespace(project_with_access), current_user: current_user)

            # Since one of the ancestors of project_with_access has without_explicit_access_project set as the template
            # repository, we allow the user to read the template
            expect(expected_graphql_data["projectId"]).to eq(without_explicit_access_project.id)
            expect(expected_graphql_data["name"]).to eq("without_explicit_access_template")
            expect(expected_graphql_data["content"]).to eq("some content")

            expect(response).to have_gitlab_http_status(:ok)
            expect(graphql_errors).to be_nil
          end
        end

        context 'when the user does not have access to from_namespace' do
          let_it_be(:project_without_access) { create(:project, group: subgroup) }

          it 'does not allow the user to read the template' do
            post_graphql(query_with_from_namespace(project_without_access), current_user: current_user)

            expect(expected_graphql_data).to be_nil
          end
        end
      end
    end
  end
end
