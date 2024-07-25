<script>
import { GlButton, GlCollapsibleListbox, GlLabel, GlIcon } from '@gitlab/ui';
import { __ } from '~/locale';
import SourceEditor from '~/vue_shared/components/source_editor.vue';
import LabelsSelect from '~/sidebar/components/labels/labels_select_widget/labels_select_root.vue';
import autoflowConfigQuery from '../graphql/autoflow_config.query.graphql';
import saveAutoflowSettingsMutation from '../graphql/save_autoflow_settings.mutation.graphql';
import { convertCodeToConfig, convertConfigToCode, optionsTree } from '../constants';

export default {
  name: 'AutoflowSettings',
  inject: ['fullPath'],
  optionsTree,
  rootActionItems: [{ text: __('Assign issue label'), value: 'add_label' }],
  components: {
    SourceEditor,
    GlButton,
    GlCollapsibleListbox,
    GlLabel,
    LabelsSelect,
    GlIcon,
  },
  data() {
    return {
      repository: '',
      content: '',
      selectedRootTrigger: '',
      selectedTrigger: '',
      selectedAction: this.$options.rootActionItems[0].value,
      selectedLabels: [],
      configurations: [],
      isEditing: false,
    };
  },
  watch: {
    selectedRootTrigger: {
      handler(newValue) {
        if (newValue) this.selectedTrigger = this.triggerItems[0].value;
      },
      immediate: true,
    },
  },
  apollo: {
    repository: {
      query: autoflowConfigQuery,
      variables() {
        return {
          fullPath: this.fullPath,
        };
      },
      update(data) {
        return data.project.repository;
      },
      result({ data }) {
        this.content = data.project.repository.blobs.nodes[0].rawBlob;
        this.configurations = convertCodeToConfig(this.content);
      },
    },
  },
  computed: {
    rootTriggerItems() {
      const items = this.$options.optionsTree;
      return items.filter((item) =>
        item.children.some(
          (child) => !this.configurations.some((config) => config.trigger.value === child.value),
        ),
      );
    },
    triggerItems() {
      const items = this.$options.optionsTree.find(
        (item) => item.value === this.selectedRootTrigger,
      ).children;
      return items.filter(
        (item) => !this.configurations.some((config) => config.trigger.value === item.value),
      );
    },
  },
  methods: {
    async saveChanges() {
      const result = await this.$apollo.mutate({
        mutation: saveAutoflowSettingsMutation,
        variables: {
          projectPath: this.fullPath,
          content: this.content,
        },
      });

      this.content = result.data.commitCreate.content[0];
      this.configurations = convertCodeToConfig(this.content);
    },
    selectLabels({ labels }) {
      this.selectedLabels = [labels.pop()];
      this.saveConfiguration();
    },
    saveConfiguration() {
      this.configurations.push({
        rootTrigger: this.rootTriggerItems.find((item) => item.value === this.selectedRootTrigger),
        trigger: this.triggerItems.find((item) => item.value === this.selectedTrigger),
        action: { attribute: 'labels', value: this.selectedLabels },
      });
      convertConfigToCode(this.configurations);
      this.selectedLabels = [];
      this.selectedRootTrigger = '';
      this.selectedTrigger = '';
      this.isEditing = false;
      this.content = convertConfigToCode(this.configurations);
    },
    removeConfiguration(index) {
      this.configurations.splice(index, 1);
      this.content = convertConfigToCode(this.configurations);
    },
    removeLabel(label) {
      this.selectedLabels = this.selectedLabels.filter((l) => l.id !== label);
    },
  },
};
</script>

<template>
  <div>
    <h4>{{ __('Flows') }}</h4>
    <div v-for="(config, index) in configurations" :key="index" class="gl-mb-5">
      <span class="gl-border-solid gl-border-gray-100 gl-rounded-base gl-shadow gl-p-3">{{
        config.rootTrigger.text
      }}</span>
      <gl-icon name="commit" class="gl-text-gray-400" />
      <span class="gl-border-solid gl-border-gray-100 gl-rounded-base gl-shadow gl-p-3">{{
        config.trigger.text
      }}</span>
      <gl-icon name="attention-solid" class="gl-text-gray-400 gl-ml-2" />
      <span class="gl-border-solid gl-border-gray-100 gl-rounded-base gl-shadow gl-p-3">
        Set {{ config.action.attribute }}:
        <gl-label
          v-for="label in config.action.value"
          :key="label.title"
          class="gl-mr-2 gl-mb-2"
          scoped
          :title="label.title"
          background-color="#6699cc"
          :show-close-button="false"
          tooltip-placement="top"
      /></span>
      <gl-button category="tertiary" icon="remove" @click="removeConfiguration(index)" />
    </div>

    <gl-button
      v-if="!isEditing && rootTriggerItems.length"
      variant="confirm"
      @click="isEditing = true"
      >{{ __('Add configuration') }}</gl-button
    >
    <template v-else-if="isEditing">
      <h4>{{ __('Triggers') }}</h4>
      <gl-collapsible-listbox
        v-model="selectedRootTrigger"
        :items="rootTriggerItems"
        placement="right"
      />
      <gl-collapsible-listbox
        v-if="selectedRootTrigger && triggerItems.length > 0"
        v-model="selectedTrigger"
        :items="triggerItems"
        placement="right"
        class="gl-ml-4"
      />
      <template v-if="selectedTrigger">
        <h4>{{ __('Actions') }}</h4>
        <gl-collapsible-listbox
          v-model="selectedAction"
          :items="$options.rootActionItems"
          placement="right"
        />
        <labels-select
          :full-path="fullPath"
          :selected-labels="selectedLabels"
          :attr-workspace-path="fullPath"
          issuable-type="issue"
          workspace-type="project"
          label-create-type="project"
          variant="embedded"
          show-embedded-labels-list
          allow-label-remove
          class="gl-mt-3"
          @updateSelectedLabels="selectLabels"
          @onLabelRemove="removeLabel"
        />
        <gl-button @click="isEditing = false">
          {{ __('Cancel') }}
        </gl-button>
      </template>
    </template>

    <h4 class="gl-my-6">{{ __('Resulting code') }}</h4>
    <source-editor v-model="content" file-name="flow.py" language="python"></source-editor>
    <gl-button variant="confirm" class="gl-mt-4 gl-ml-4" @click="saveChanges">{{
      __('Save changes')
    }}</gl-button>
  </div>
</template>
