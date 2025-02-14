<script>
import { GlButton, GlFormGroup, GlIcon } from '@gitlab/ui';
import { __ } from '~/locale';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';
import SingleChoiceSelector from '~/vue_shared/components/single_choice_selector.vue';
import SingleChoiceSelectorItem from '~/vue_shared/components/single_choice_selector_item.vue';
import ImportByUrlForm from './import_by_url_form.vue';

export default {
  components: {
    GlButton,
    GlFormGroup,
    GlIcon,
    MultiStepFormTemplate,
    SingleChoiceSelector,
    SingleChoiceSelectorItem,
    ImportByUrlForm,
  },
  inject: ['import'],
  props: {
    option: {
      type: Object,
      required: false,
      default: () => {},
    },
    namespaceId: {
      type: Number,
      required: true,
    },
  },
  data() {
    return {
      selectedImportPath: null,
      selectedImportName: null,
      currentStep: 2,
    };
  },
  computed: {
    availableImports() {
      return [
        ...(this.import.gitlab_enabled
          ? [
              {
                path: `${this.import.gitlab_import_path}?namespace_id=${this.namespaceId}`,
                icon: 'tanuki',
                title: __('GitLab'),
                name: 'gitlab',
              },
            ]
          : []),
        ...(this.import.github_enabled
          ? [
              {
                path: this.import.github_import_path,
                icon: 'github',
                title: __('GitHub'),
                name: 'github',
              },
            ]
          : []),
        ...(this.import.bitbucket_enabled
          ? [
              {
                path: this.import.bitbucket_import_path,
                icon: 'bitbucket',
                title: __('Bitbucket Cloud'),
                name: 'bitbucket-cloud',
                disabled: !this.import.bitbucket_import_configured,
                disabledMessage: this.import.bitbucket_disabled_message,
              },
            ]
          : []),
        ...(this.import.bitbucket_server_enabled
          ? [
              {
                path: this.import.bitbucket_server_import_path,
                icon: 'bitbucket',
                title: __('Bitbucket Server'),
                name: 'bitbucket-server',
              },
            ]
          : []),
        ...(this.import.fogbugz_enabled
          ? [
              {
                path: this.import.fogbugz_import_path,
                icon: 'bug',
                title: __('FogBugz'),
                name: 'fogbugz',
              },
            ]
          : []),
        ...(this.import.gitea_enabled
          ? [
              {
                path: this.import.gitea_import_path,
                icon: 'gitea',
                title: __('Gitea'),
                name: 'gitea',
              },
            ]
          : []),
        ...(this.import.git_enabled
          ? [
              {
                path: null,
                icon: 'link',
                title: __('Project URL'),
                name: 'url',
              },
            ]
          : []),
      ];
    },
    nextStepHref() {
      return this.selectedImportPath ? this.selectedImportPath : false;
    },
  },
  created() {
    this.selectedImportPath = this.availableImports[0].path;
    this.selectedImportName = this.availableImports[0].name;
  },
  methods: {
    selectImportPath(name) {
      this.selectedImportName = name;
      this.selectedImportPath = this.availableImports.find((item) => item.name === name).path;
    },
    onBack() {
      this.currentStep -= 1;
    },
    onNext() {
      if (this.selectedImportPath === null) this.currentStep += 1;
    },
  },
};
</script>

<template>
  <div>
    <multi-step-form-template v-if="currentStep === 2" :title="option.title" :current-step="2">
      <template #form>
        <gl-form-group :label="s__('ProjectsNew|Import project from')">
          <single-choice-selector :checked="selectedImportName" @change="selectImportPath">
            <single-choice-selector-item
              v-for="item in availableImports"
              :key="item.name"
              :value="item.name"
              :disabled="item.disabled"
              :disabled-message="item.disabledMessage"
            >
              <gl-icon :name="item.icon" />
              {{ item.title }}
            </single-choice-selector-item>
          </single-choice-selector>
        </gl-form-group>
      </template>
      <template #next>
        <gl-button
          v-if="selectedImportPath"
          category="primary"
          variant="confirm"
          :href="nextStepHref"
        >
          {{ __('Next step') }}
        </gl-button>
        <gl-button v-else category="primary" variant="confirm" @click="onNext">
          {{ __('Next step') }}
        </gl-button>
      </template>
      <template #back>
        <gl-button category="primary" variant="default" @click="$emit('back')">
          {{ __('Go back') }}
        </gl-button>
      </template>
    </multi-step-form-template>

    <import-by-url-form v-if="currentStep === 3" @back="onBack" />
  </div>
</template>
