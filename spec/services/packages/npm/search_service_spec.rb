# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Npm::SearchService, type: :service, feature_category: :package_registry do
  let_it_be(:user) { create(:user) }
  let_it_be(:group) { create(:group) }
  let_it_be(:subgroup) { create(:group, parent: group) }
  let_it_be(:project) { create(:project, namespace: subgroup) }
  let_it_be(:package_a) { create(:npm_package, project: project, name: 'DummyPackageA') }
  let_it_be(:packages_b) { create_list(:npm_package, 3, project: project, name: 'DummyPackageB') }
  let_it_be(:packages_c) { create_list(:npm_package, 3, project: project, name: 'DummyPackageC') }
  let_it_be(:package_d) { create(:npm_package, project: project, name: 'FooBarD') }
  let_it_be(:other_package) { create(:npm_package, name: 'DummyPackageA') }

  let(:search_term) { 'ummy' }
  let(:per_page) { 5 }
  let(:padding) { 0 }
  let(:options) { { text: search_term, size: per_page, from: padding } }

  describe '#execute' do
    subject { described_class.new(user, target, options).execute }

    shared_examples 'handling all conditions' do
      it { expect(subject[:packages]).to match_array([package_a, packages_b.last, packages_c.last]) }

      context 'with a smaller per page count' do
        let(:per_page) { 2 }

        it { expect(subject[:packages]).to match_array([package_a, packages_b.last]) }
      end

      context 'with 0 per page count' do
        let(:per_page) { 0 }

        it { expect(subject[:packages]).to match_array([]) }
      end

      context 'with a negative per page count' do
        let(:per_page) { -1 }

        it { is_expected.to be_error }
      end

      context 'with a padding' do
        let(:padding) { 2 }

        it { expect(subject[:packages]).to match_array([packages_c.last]) }
      end

      context 'with a too high padding' do
        let(:padding) { 5 }

        it { expect(subject[:packages]).to match_array([]) }
      end

      context 'with a negative padding' do
        let(:padding) { -1 }

        it { is_expected.to be_error }
      end

      context 'with no search term' do
        let(:search_term) { nil }

        it { is_expected.to be_error }
      end

      context 'with non-installable packages' do
        before do
          package_a.update_column(:status, 2)
        end

        it { expect(subject[:packages]).to match_array([packages_b.last, packages_c.last]) }
      end

      context 'with prefix search term' do
        let(:search_term) { 'dummy' }

        it { expect(subject[:packages]).to match_array([package_a, packages_b.last, packages_c.last]) }
      end

      context 'with suffix search term' do
        let(:search_term) { 'packagec' }

        it { expect(subject[:packages]).to match_array([packages_c.last]) }
      end

      context 'with per page more than the maximum' do
        let(:per_page) { 100 }

        before do
          stub_const('::Packages::Npm::SearchService::MAX_PER_PAGE', 2)
        end

        it { expect(subject[:packages]).to match_array([package_a, packages_b.last]) }
      end

      context 'without per page' do
        let(:per_page) { nil }

        it 'uses the default per page count' do
          expect(::Packages::Package).to receive(:limit).with(Kaminari.config.default_per_page).and_call_original

          subject
        end
      end
    end

    context 'with project' do
      let(:target) { project }

      before_all do
        project.add_developer(user)
      end

      it_behaves_like 'handling all conditions'
    end

    context 'with subgroup' do
      let(:target) { subgroup }

      before_all do
        subgroup.add_developer(user)
      end

      it_behaves_like 'handling all conditions'
    end

    context 'with group' do
      let(:target) { group }

      context 'when user is a group member' do
        before_all do
          group.add_developer(user)
        end

        it_behaves_like 'handling all conditions'
      end

      context 'when user is not a group member' do
        context 'with public registry in private group/project' do
          before_all do
            [subgroup, group, project].each do |entity|
              entity.update_column(:visibility_level, Gitlab::VisibilityLevel.const_get(:PRIVATE, false))
            end
            project.project_feature.update!(package_registry_access_level: ::ProjectFeature::PUBLIC)
          end

          before do
            stub_application_setting(package_registry_allow_anyone_to_pull_option: true)
          end

          it_behaves_like 'handling all conditions'
        end
      end
    end
  end
end
