# frozen_string_literal: true

module Gitlab
  module Graphql
    module Mcp
      module Tools
        class GetProjectIssuesTool < McpToolBase
          class << self
            def build_query_v0_1_0
              <<~GRAPHQL
                query(
                  $projectPath: ID!,
                  $iids: [String!],
                  $state: IssuableState,
                  $labelName: [String!],
                  $assigneeUsernames: [String!],
                  $authorUsername: String,
                  $milestoneTitle: [String!],
                  $first: Int
                ) {
                  project(fullPath: $projectPath) {
                    issues(
                      iids: $iids,
                      state: $state,
                      labelName: $labelName,
                      assigneeUsernames: $assigneeUsernames,
                      authorUsername: $authorUsername,
                      milestoneTitle: $milestoneTitle,
                      first: $first
                    ) {
                      nodes {
                        id
                        iid
                        title
                        description
                        state
                        webUrl
                        createdAt
                        updatedAt
                        closedAt
                        confidential
                        author {
                          id
                          name
                          username
                          avatarUrl
                          webUrl
                        }
                        assignees {
                          nodes {
                            id
                            name
                            username
                            avatarUrl
                            webUrl
                          }
                        }
                        labels {
                          nodes {
                            id
                            title
                            color
                            description
                          }
                        }
                        milestone {
                          id
                          title
                          description
                          dueDate
                          startDate
                          state
                        }
                      }
                      pageInfo {
                        hasNextPage
                        hasPreviousPage
                        startCursor
                        endCursor
                      }
                    }
                  }
                }
              GRAPHQL
            end
          end

          register_version '0.1.0', {
            operation_name: 'project',
            graphql_operation: build_query_v0_1_0
          }

          def build_variables
            base_variables
          end

          # protected

          # Example of adding new variable for newer version
          # def build_variables_0_2_0
          #   base_variables.merge(
          #     includeArchived: params[:include_archived] # New param in v0.2.0
          #   )
          # end

          private

          def base_variables
            {
              projectPath: params[:project_path],
              iids: params[:iids],
              state: params[:state],
              labelName: params[:label_name],
              assigneeUsernames: params[:assignee_usernames],
              authorUsername: params[:author_username],
              milestoneTitle: params[:milestone_title],
              first: params[:limit] || 20
            }.compact
          end
        end
      end
    end
  end
end
