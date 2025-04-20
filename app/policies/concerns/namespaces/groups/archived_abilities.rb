# frozen_string_literal: true

module Namespaces
  module Groups
    module ArchivedAbilities
      extend ActiveSupport::Concern

      ARCHIVED_ABILITIES = %i[
        request_access
        upload_file
        award_emoji
        create_projects
        create_subgroup
        import_projects
        transfer_projects
        create_package
        create_custom_emoji
        admin_milestone
        admin_label
        admin_issue
        admin_issue_board
        admin_issue_board_list
        admin_work_item
        create_resource_access_tokens
        manage_resource_access_tokens
        admin_achievement
        award_achievement
      ].freeze

      ARCHIVED_FEATURES = %i[
        issue
        issue_board_list
        label
        milestone
        package
        merge_request
        snippet
        wiki
        design
        note
        pipeline
        pipeline_schedule
        build
        trigger
        environment
        deployment
        commit_status
        container_image
        pages
        cluster
        release
        timelog
      ].freeze

      class_methods do
        def archived_abilities
          ARCHIVED_ABILITIES
        end

        def archived_features
          ARCHIVED_FEATURES
        end
      end
    end
  end
end
