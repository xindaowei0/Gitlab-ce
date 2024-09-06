# frozen_string_literal: true

require 'spec_helper'

RSpec.describe CascadingSettingsHelper, feature_category: :groups_and_projects do
  let!(:parent_group) { build_stubbed(:group, :private, namespace_settings: build_stubbed(:namespace_settings)) }
  let!(:subgroup1) { build_stubbed(:group, :private, parent: parent_group) }
  let(:project) { build_stubbed(:project, group: parent_group) }

  describe '#cascading_settings_tooltip_data' do
    attribute = :math_rendering_limits_enabled

    subject(:tooltip_data) do
      helper.cascading_settings_tooltip_data(
        attribute,
        object,
        ->(locked_ancestor) { edit_group_path(locked_ancestor, anchor: 'js-permissions-settings') }
      )
    end

    shared_examples_for 'tooltip data for locked by an application setting' do
      it 'returns expected hash' do
        expect(tooltip_data).to match({
          tooltip_data: {
            locked_by_application_setting: true,
            locked_by_ancestor: false
          }.to_json,
          testid: 'cascading-settings-lock-icon'
        })
      end
    end

    shared_examples_for 'tooltip data for locked by an ancestor namespace' do
      it 'returns expected hash' do
        expect(tooltip_data).to match({
          tooltip_data: {
            locked_by_application_setting: false,
            locked_by_ancestor: true,
            ancestor_namespace: {
              full_name: parent_group.full_name,
              path: edit_group_path(parent_group, anchor: 'js-permissions-settings')
            }
          }.to_json,
          testid: 'cascading-settings-lock-icon'
        })
      end
    end

    context 'with group passed as `object` argument' do
      let(:object) { subgroup1 }

      context 'when locked by an application setting' do
        before do
          allow(subgroup1.namespace_settings).to receive("#{attribute}_locked_by_application_setting?").and_return(true)
          allow(subgroup1.namespace_settings).to receive("#{attribute}_locked_by_ancestor?").and_return(false)
        end

        it_behaves_like 'tooltip data for locked by an application setting'
      end

      context 'when locked by an ancestor namespace' do
        before do
          allow(subgroup1.namespace_settings)
            .to receive("#{attribute}_locked_by_application_setting?").and_return(false)
          allow(subgroup1.namespace_settings).to receive("#{attribute}_locked_by_ancestor?").and_return(true)
          allow(subgroup1.namespace_settings)
            .to receive("#{attribute}_locked_ancestor").and_return(parent_group.namespace_settings)
        end

        it_behaves_like 'tooltip data for locked by an ancestor namespace'
      end
    end

    context 'with project passed as `object` argument' do
      let(:object) { project }

      context 'when locked by an application setting' do
        before do
          allow(project.project_setting).to receive("#{attribute}_locked_by_application_setting?").and_return(true)
          allow(project.project_setting).to receive("#{attribute}_locked_by_ancestor?").and_return(false)
        end

        it_behaves_like 'tooltip data for locked by an application setting'
      end

      context 'when locked by an ancestor namespace' do
        before do
          allow(project.project_setting).to receive("#{attribute}_locked_by_application_setting?").and_return(false)
          allow(project.project_setting).to receive("#{attribute}_locked_by_ancestor?").and_return(true)
          allow(project.project_setting)
            .to receive("#{attribute}_locked_ancestor").and_return(parent_group.namespace_settings)
        end

        it_behaves_like 'tooltip data for locked by an ancestor namespace'
      end
    end
  end

  describe '#cascading_setting_locked?' do
    let(:attribute) { :math_rendering_limits_enabled }

    context 'when `object` argument is `nil`' do
      it 'returns `false`' do
        expect(helper.cascading_setting_locked?(attribute, nil)).to eq(false)
      end
    end

    context 'with group passed as `object` argument' do
      context 'when `*_locked?` method does not exist' do
        it 'returns `false`' do
          expect(helper.cascading_setting_locked?(:attribute_that_does_not_exist, parent_group)).to eq(false)
        end
      end

      context 'when `*_locked?` method does exist' do
        before do
          allow(parent_group.namespace_settings).to receive(:"#{attribute}_locked?").and_return(true)
        end

        it 'calls corresponding `*_locked?` method' do
          helper.cascading_setting_locked?(attribute, parent_group, include_self: true)

          expect(parent_group.namespace_settings).to have_received(:"#{attribute}_locked?").with(include_self: true)
        end
      end
    end

    context 'with project passed as `object` argument' do
      context 'when `*_locked?` method does not exist' do
        it 'returns `false`' do
          expect(helper.cascading_setting_locked?(:attribute_that_does_not_exist, project)).to eq(false)
        end
      end

      context 'when `*_locked?` method does exist' do
        before do
          allow(project.project_setting).to receive(:"#{attribute}_locked?").and_return(true)
        end

        it 'calls corresponding `*_locked?` method' do
          helper.cascading_setting_locked?(attribute, project, include_self: true)

          expect(project.project_setting).to have_received(:"#{attribute}_locked?").with(include_self: true)
        end
      end
    end
  end
end
