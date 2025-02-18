# frozen_string_literal: true

module BulkImports
  module Projects
    module Pipelines
      class ProjectPipeline
        include Pipeline
        include HexdigestCacheStrategy

        # This is not a file extraction pipeline. How should these be handled? We can:
        # - Remove these entirely and make all DT relations be file-based
        # - Use a different pipeline for these when performing air-gapped migration. I'm not a fan of this because it
        #   means we'll need to keep parity between air-gapped and normal migrations
        # - Use different class attributes depending on the import configuration. Is that even possible?

        abort_on_failure!

        extractor ::BulkImports::Common::Extractors::GraphqlExtractor, query: Graphql::GetProjectQuery
        transformer ::BulkImports::Common::Transformers::ProhibitedAttributesTransformer
        transformer ::BulkImports::Projects::Transformers::ProjectAttributesTransformer

        def load(context, data)
          project = ::Projects::CreateService.new(context.current_user, data).execute

          if project.persisted?
            context.entity.update!(project: project, organization: nil)

            project
          else
            raise(::BulkImports::Error, "Unable to import project #{project.full_path}. #{project.errors.full_messages}.")
          end
        end
      end
    end
  end
end
