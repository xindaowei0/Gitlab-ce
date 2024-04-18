# frozen_string_literal: true

module Support
  module FactoriesByModel
    def self.find(model)
      @seen_models ||= Set.new
      return [] if @seen_models.include?(model)

      @factories_by_model ||=
        begin
          group = FactoryBot.factories.group_by do |factory|
            class_name = factory.send(:class_name)
            class_name = class_name.to_s.camelize if class_name.is_a?(Symbol)
            class_name.constantize if class_name.is_a?(String)
          end
          group.delete(nil)
          group
        end

      @seen_models << model

      @factories_by_model[model] || []
    end
  end
end

RSpec.shared_examples 'Factories check' do
  # Some EE models check licensed features so stub them.
  shared_context 'with licensed features' do
    licensed_features = %i[
      board_milestone_lists
      board_assignee_lists
    ].index_with(true)

    if Gitlab.jh?
      licensed_features.merge! %i[
        dingtalk_integration
        feishu_bot_integration
      ].index_with(true)
    end

    before do
      stub_licensed_features(licensed_features)
    end
  end

  shared_context 'with database views' do
    # Some factories and their corresponding models are based on
    # database views. In order to use those, we have to swap the
    # view out with a table of the same structure.
    factories_based_on_view = %i[
      postgres_index
      postgres_index_bloat_estimate
      postgres_autovacuum_activity
    ].to_set.freeze

    before do
      factories_based_on_view.each do |factory|
        view = build(factory).class.table_name
        view_gitlab_schema = Gitlab::Database::GitlabSchema.table_schema(view)
        Gitlab::Database::EachDatabase.each_connection(include_shared: false) do |connection|
          next unless Gitlab::Database.gitlab_schemas_for_connection(connection).include?(view_gitlab_schema)

          swapout_view_for_table(view, connection: connection)
        end
      end
    end
  end

  geo_configured = Gitlab.ee? && Gitlab::Geo.geo_database_configured?

  shared_examples 'factory' do |factory|
    include_context 'with licensed features' if Gitlab.ee?
    include_context 'with database views'

    skipped = []
    any = Object.new
    skip_any = skipped.include?([factory.name, any])

    before do
      stub_composer_cache_object_storage # [:composer_cache_file, :object_storage]
      stub_package_file_object_storage # [:package_file, :object_storage]
      debian_component_file_object_storage # [:debian_project_component_file, :object_storage]
      debian_distribution_release_file_object_storage # [:debian_project_distribution, :object_storage]
      stub_rpm_repository_file_object_storage # [:rpm_repository_file, :object_storage]
    end

    describe "#{factory.name} factory" do
      before(:context) do
        skip 'Geo DB is not set up' if factory.name.start_with?('geo') && !geo_configured
      end

      it 'does not raise error when built' do
        # We use `skip` here because using `build` mostly work even if
        # factories break when creating them.
        skip 'Factory skipped linting due to legacy error' if skip_any

        expect { build(factory.name) }.not_to raise_error
      end

      it 'does not raise error when created' do
        pending 'Factory skipped linting due to legacy error' if skip_any

        expect { create(factory.name) }.not_to raise_error # rubocop:disable Rails/SaveBang -- It's not Rails
      end

      factory.definition.defined_traits.map(&:name).each do |trait_name|
        skip_trait = skip_any || skipped.include?([factory.name, trait_name.to_sym])

        describe "linting :#{trait_name} trait" do
          it 'does not raise error when created' do
            skip 'Trait skipped linting due to legacy error' if skip_trait

            expect { create(factory.name, trait_name) }.not_to raise_error
          end
        end
      end
    end
  end

  factories = Support::FactoriesByModel.find(described_class)
  factories.each do |factory|
    it_behaves_like 'factory', factory
  end
end

# Entry point for checking factories per model.
#
# This shared example is automatically whenever a spec of type `:model` is run.
RSpec.shared_examples 'Factories for models', type: :model do # rubocop:disable RSpec/SharedGroupsMetadata -- Shared example is run within every spec tagged `type: :model`
  it_behaves_like 'Factories check'
end

# Entry point for checking factories per model.
#
# This shared example is automatically whenever a spec of type `:lib` is run.
RSpec.shared_examples 'Factories for lib', type: :lib do # rubocop:disable RSpec/SharedGroupsMetadata -- Shared example is run within every spec tagged `type: :lib`
  it_behaves_like 'Factories check'
end
