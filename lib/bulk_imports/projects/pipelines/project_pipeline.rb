# frozen_string_literal: true

module BulkImports
  module Projects
    module Pipelines
      class ProjectPipeline
        include Pipeline
        include HexdigestCacheStrategy

        abort_on_failure!

        transformer ::BulkImports::Common::Transformers::ProhibitedAttributesTransformer
        transformer ::BulkImports::Projects::Transformers::ProjectAttributesTransformer

        def extract(context)
          project_data = project_extractor.extract(context)
          context.extra[:user_id] = project_data.data.first['creator_id']
          creator_data = user_extractor.extract(context)

          return project_data if context.entity.migrate_banned_contributions
          return project_data unless creator_data.data.first['state'] == 'banned'

          context.entity.skip!

          BulkImports::Pipeline::ExtractedData.new(data: nil)
        end

        def load(context, data)
          project = ::Projects::CreateService.new(context.current_user, data).execute

          if project.persisted?
            context.entity.update!(project: project, organization: nil)

            project
          else
            raise(::BulkImports::Error, "Unable to import project #{project.full_path}. #{project.errors.full_messages}.")
          end
        end

        private

        def project_extractor
          @project_extractor ||= BulkImports::Common::Extractors::RestExtractor.new(query: BulkImports::Common::Rest::GetProjectQuery)
        end

        def user_extractor
          @user_extractor ||= BulkImports::Common::Extractors::RestExtractor.new(query: BulkImports::Common::Rest::GetUserQuery)
        end
      end
    end
  end
end
