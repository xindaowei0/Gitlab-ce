# frozen_string_literal: true

module Types
  class TodoType < BaseObject
    graphql_name 'Todo'
    description 'Representing a to-do entry'

    connection_type_class Types::CountableConnectionType

    present_using TodoPresenter

    authorize :read_todo

    field :id, GraphQL::Types::ID,
          description: 'ID of the to-do item.',
          null: false

    field :project, Types::ProjectType,
          description: 'Project this to-do item is associated with.',
          null: true

    field :group, 'Types::GroupType',
          description: 'Group this to-do item is associated with.',
          null: true

    field :author, Types::UserType,
          description: 'Author of this to-do item.',
          null: false

    field :action, Types::TodoActionEnum,
          description: 'Action of the to-do item.',
          null: false

    field :target, Types::TodoableInterface,
          description: 'Target of the to-do item.',
          calls_gitaly: true,
          null: false

    field :target_type, Types::TodoTargetEnum,
          description: 'Target type of the to-do item.',
          null: false

    field :target_path, GraphQL::Types::String,
          description: 'Web path of the target that generated the to-do item.',
          null: true

    field :body, GraphQL::Types::String,
          description: 'Body of the to-do item.',
          null: false,
          calls_gitaly: true # TODO This is only true when `target_type` is `Commit`. See https://gitlab.com/gitlab-org/gitlab/issues/34757#note_234752665

    field :state, Types::TodoStateEnum,
          description: 'State of the to-do item.',
          null: false

    field :created_at, Types::TimeType,
          description: 'Timestamp this to-do item was created.',
          null: false

    field :note, Types::Notes::NoteType,
          description: 'Note which created this to-do item.',
          null: true

    field :member_access_type, GraphQL::Types::String,
          description: 'Access type of access request to-do items.',
          null: true

    field :access_request_url, GraphQL::Types::String,
          description: 'URL of the access request for access request to-do items.',
          null: true

    field :access_request_target_name, GraphQL::Types::String,
          description: 'Name of the target of the access request for access request to-do items.',
          null: true

    def project
      Gitlab::Graphql::Loaders::BatchModelLoader.new(Project, object.project_id).find
    end

    def group
      Gitlab::Graphql::Loaders::BatchModelLoader.new(Group, object.group_id).find
    end

    def author
      Gitlab::Graphql::Loaders::BatchModelLoader.new(User, object.author_id).find
    end

    def target
      if object.for_commit?
        Gitlab::Graphql::Loaders::BatchCommitLoader.new(
          container_class: Project,
          container_id: object.project_id,
          oid: object.commit_id
        ).find
      else
        Gitlab::Graphql::Loaders::BatchModelLoader.new(target_type_class, object.target_id).find
      end
    end

    private

    def target_type_class
      klass = object.target_type.safe_constantize
      raise "Invalid target type \"#{object.target_type}\"" unless klass < Todoable

      klass
    end

    def access_request_target_name
      return unless object.member_access_requested?
      return unless object.target.instance_of?(Group) || object.target.instance_of?(Project)

      object.target.name
    end
  end
end

Types::TodoType.prepend_mod
