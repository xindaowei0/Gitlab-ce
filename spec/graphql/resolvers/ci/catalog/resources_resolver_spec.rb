# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::Ci::Catalog::ResourcesResolver, feature_category: :pipeline_composition do
  include GraphqlHelpers

  let_it_be(:namespace) { create(:group) }
  let_it_be(:private_namespace_project) { create(:project, :private, name: 'z private test', namespace: namespace) }
  let_it_be(:private_namespace_project_2) { create(:project, :private, name: 'a private test', namespace: namespace) }
  let_it_be(:public_namespace_project) do
    create(:project, :public, name: 'public', description: 'Test', namespace: namespace)
  end

  let_it_be(:internal_project) { create(:project, :internal, name: 'internal') }
  let_it_be(:private_resource) { create(:ci_catalog_resource, :published, project: private_namespace_project) }
  let_it_be(:private_resource_2) { create(:ci_catalog_resource, project: private_namespace_project_2) }
  let_it_be(:public_resource) do
    create(:ci_catalog_resource, :published, project: public_namespace_project, verification_level: 100)
  end

  let_it_be(:internal_resource) { create(:ci_catalog_resource, :published, project: internal_project) }
  let_it_be(:user) { create(:user) }

  let(:ctx) { { current_user: user } }
  let(:search) { nil }
  let(:sort) { nil }
  let(:scope) { nil }
  let(:project_path) { nil }
  let(:verification_level) { nil }
  let(:topics) { [] }

  let(:args) do
    {
      project_path: project_path,
      sort: sort,
      search: search,
      scope: scope,
      verification_level: verification_level,
      topics: topics
    }.compact
  end

  subject(:result) { resolve(described_class, ctx: ctx, args: args) }

  describe '#resolve' do
    context 'with an authorized user' do
      before_all do
        namespace.add_reporter(user)
        internal_project.add_reporter(user)
      end

      context 'when sort argument is not provided' do
        it 'returns all catalog resources sorted by descending created date' do
          expect(result.items.pluck(:name)).to eq(['internal', 'public', 'z private test'])
        end
      end

      context 'when the sort argument is provided' do
        let(:sort) { 'NAME_DESC' }

        it 'returns all published catalog resources sorted by descending name' do
          expect(result.items.pluck(:name)).to eq(['z private test', 'public', 'internal'])
        end
      end

      context 'when the search argument is provided' do
        let(:search) { 'test' }

        it 'returns published catalog resources that match the search term' do
          expect(result.items.pluck(:name)).to contain_exactly('z private test', 'public')
        end
      end

      context 'with scope argument' do
        it 'defaults to :all and returns all catalog resources' do
          expect(result.items.to_a.size).to be(3)
          expect(result.items.pluck(:name)).to contain_exactly('public', 'internal', 'z private test')
        end

        context 'when the scope argument is :namespaces' do
          let(:scope) { 'NAMESPACES' }

          it 'returns projects of the namespaces the user is a member of' do
            namespace = create(:namespace, owner: user)
            internal_public_project = create(:project, :internal, name: 'internal public', namespace: namespace)
            create(:ci_catalog_resource, :published, project: internal_public_project)

            expect(result.items.to_a.size).to be(4)
            expect(result.items.pluck(:name)).to contain_exactly('public', 'internal public', 'internal',
              'z private test')
          end
        end

        context 'when the scope is invalid' do
          let(:scope) { 'INVALID' }

          it 'defaults to :all and returns all catalog resources' do
            expect(result.items.to_a.size).to be(3)
            expect(result.items.pluck(:name)).to contain_exactly('public', 'internal', 'z private test')
          end
        end
      end

      context 'with verification_level argument' do
        let(:verification_level) { :gitlab_maintained }

        it 'returns published catalog resources that match the verification level' do
          expect(result.items.pluck(:name)).to contain_exactly('public')
        end
      end

      context 'with topics argument' do
        let_it_be(:topic_ruby) { create(:topic, name: 'ruby') }
        let_it_be(:topic_rails) { create(:topic, name: 'rails') }
        let_it_be(:topic_gitlab) { create(:topic, name: 'gitlab') }

        before_all do
          create(:project_topic, project: public_namespace_project, topic: topic_ruby)
          create(:project_topic, project: public_namespace_project, topic: topic_rails)
          create(:project_topic, project: internal_project, topic: topic_gitlab)
        end

        context 'when filtering by multiple topics' do
          let(:topics) { %w[ruby gitlab] }

          it 'returns resources with projects matching any of the given topic names' do
            ordered_names = result.items.reorder('catalog_resources.name DESC').pluck(:name)
            expect(ordered_names).to eq(%w[public internal])
          end
        end

        context 'when filtering by a single topic' do
          let(:topics) { %w[ruby] }

          it 'returns resources with projects matching the topic name' do
            ordered_names = result.items.reorder('catalog_resources.name DESC').pluck(:name)
            expect(ordered_names).to contain_exactly('public')
          end
        end

        context 'when combining with other filters' do
          context 'with search' do
            let(:topics) { %w[ruby] }
            let(:search) { 'Test' }

            it 'returns resources matching both filters' do
              ordered_names = result.items.reorder('catalog_resources.name DESC').pluck(:name)
              expect(ordered_names).to contain_exactly('public')
            end
          end

          context 'with verification level' do
            let(:topics) { %w[ruby] }
            let(:verification_level) { :gitlab_maintained }

            it 'returns resources matching both filters' do
              ordered_names = result.items.reorder('catalog_resources.name DESC').pluck(:name)
              expect(ordered_names).to contain_exactly('public')
            end
          end

          context 'with scope' do
            let(:topics) { %w[ruby] }
            let(:scope) { 'NAMESPACES' }

            it 'returns resources matching both filters' do
              ordered_names = result.items.reorder('catalog_resources.name DESC').pluck(:name)
              expect(ordered_names).to contain_exactly('public')
            end
          end

          context 'with sort' do
            let(:topics) { %w[ruby gitlab] }
            let(:sort) { 'NAME_DESC' }

            it 'returns filtered resources in sorted order' do
              ordered_names = result.items.reorder('catalog_resources.name DESC').pluck(:name)
              expect(ordered_names).to eq(%w[public internal])
            end
          end
        end

        context 'when filtering by non-existent topics' do
          let(:topics) { %w[nonexistent] }

          it 'returns no resources' do
            expect(result.items).to be_empty
          end
        end

        context 'when topics argument is empty' do
          let(:topics) { [] }

          it 'returns all visible resources' do
            ordered_names = result.items.reorder('catalog_resources.name DESC').pluck(:name)
            expect(ordered_names).to contain_exactly('public', 'internal', 'z private test')
          end
        end
      end
    end

    context 'when the user is anonymous' do
      let_it_be(:user) { nil }

      it 'returns only public projects' do
        expect(result.items.to_a.size).to be(1)
        expect(result.items.pluck(:name)).to contain_exactly('public')
      end
    end

    describe 'preloading' do
      before_all do
        namespace.add_reporter(user)
      end

      it 'avoids N+1 queries when accessing archived field' do
        control_result = nil
        control = ActiveRecord::QueryRecorder.new { control_result = result.items.map(&:archived) }

        3.times do
          project = create(:project, :private, namespace: namespace)
          create(:ci_catalog_resource, :published, project: project)
        end

        new_result = nil
        expect do
          new_result = resolve(described_class, ctx: ctx, args: args).items.map(&:archived)
        end.not_to exceed_query_limit(control)

        expect(control_result).to all(be_in([true, false]))
        expect(new_result).to all(be_in([true, false]))
        expect(new_result.size).to eq(6) # 3 original + 3 new
      end

      it 'avoids N+1 queries when accessing archived field with nested namespaces' do
        # Create nested namespaces with catalog resources
        3.times do
          nested_group = create(:group, parent: namespace)
          nested_group.add_reporter(user)
          project = create(:project, :private, namespace: nested_group)
          create(:ci_catalog_resource, :published, project: project)
        end

        control_result = nil
        control = ActiveRecord::QueryRecorder.new do
          control_result = resolve(described_class, ctx: ctx, args: args).items.map(&:archived)
        end

        # Add more nested namespace resources
        3.times do
          nested_group = create(:group, parent: namespace)
          nested_group.add_reporter(user)
          project = create(:project, :private, namespace: nested_group)
          create(:ci_catalog_resource, :published, project: project)
        end

        new_result = nil
        expect do
          new_result = resolve(described_class, ctx: ctx, args: args).items.map(&:archived)
        end.not_to exceed_query_limit(control)

        expect(control_result).to all(be_in([true, false]))
        expect(new_result).to all(be_in([true, false]))
        expect(new_result.size).to eq(9) # 3 original + 3 first batch + 3 second batch
      end

      it 'avoids N+1 queries when accessing versions and components' do
        # Create initial catalog resources with versions and components
        3.times do
          project = create(:project, :private, namespace: namespace)
          resource = create(:ci_catalog_resource, :published, project: project)
          version = create(:ci_catalog_resource_version, catalog_resource: resource)
          create(:ci_catalog_resource_component, version: version, catalog_resource: resource, project: project)
        end

        control_components = []
        control = ActiveRecord::QueryRecorder.new do
          resolve(described_class, ctx: ctx, args: args).items.each do |resource|
            control_components << resource.versions.first&.components&.to_a
          end
        end

        # Add more catalog resources with versions and components
        3.times do
          project = create(:project, :private, namespace: namespace)
          resource = create(:ci_catalog_resource, :published, project: project)
          version = create(:ci_catalog_resource_version, catalog_resource: resource)
          create(:ci_catalog_resource_component, version: version, catalog_resource: resource, project: project)
        end

        new_components = []
        expect do
          resolve(described_class, ctx: ctx, args: args).items.each do |resource|
            new_components << resource.versions.first&.components&.to_a
          end
        end.not_to exceed_query_limit(control)

        expect(control_components.flatten.compact).to all(be_a(Ci::Catalog::Resources::Component))
        expect(new_components.flatten.compact).to all(be_a(Ci::Catalog::Resources::Component))
        expect(new_components.size).to eq(9) # 3 from setup + 3 first batch + 3 second batch
      end
    end
  end
end
