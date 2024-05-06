# frozen_string_literal: true

module Resolvers
  class ProjectPipelineResolver < BaseResolver
    include LooksAhead

    type ::Types::Ci::PipelineType, null: true

    alias_method :project, :object

    argument :id, String,
      required: false,
      description: 'ID of the Pipeline. For example, "314".'

    argument :iid, GraphQL::Types::ID,
      required: false,
      description: 'IID of the Pipeline. For example, "1".'

    argument :sha, GraphQL::Types::String,
      required: false,
      description: 'SHA of the Pipeline. For example, "dyd0f15ay83993f5ab66k927w28673882x99100b".'

    validates required: { one_of: [:id, :iid, :sha], message: 'Provide one of ID, IID or SHA' }

    def resolve(id: nil, iid: nil, sha: nil, **args)
      self.lookahead = args.delete(:lookahead)

      if id
        BatchLoader::GraphQL.for(id).batch(key: project) do |ids, loader|
          finder = ::Ci::PipelinesFinder.new(project, current_user, ids: ids)

          apply_lookahead(finder.execute).each { |pipeline| loader.call(pipeline.id.to_s, pipeline) }
        end
      elsif iid
        BatchLoader::GraphQL.for(iid).batch(key: project) do |iids, loader|
          finder = ::Ci::PipelinesFinder.new(project, current_user, iids: iids)

          apply_lookahead(finder.execute).each { |pipeline| loader.call(pipeline.iid.to_s, pipeline) }
        end
      else
        BatchLoader::GraphQL.for(sha).batch(key: project) do |shas, loader|
          finder = ::Ci::PipelinesFinder.new(project, current_user, sha: shas)

          apply_lookahead(finder.execute).each { |pipeline| loader.call(pipeline.sha.to_s, pipeline) }
        end
      end
    end

    def unconditional_includes
      [
        { statuses: [:needs] }
      ]
    end

    def self.resolver_complexity(args, child_complexity:)
      complexity = super
      complexity - 10
    end
  end
end
