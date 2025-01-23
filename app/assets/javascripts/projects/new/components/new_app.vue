<script>
import {
  GlButton,
  GlButtonGroup,
  GlFormInputGroup,
  GlFormGroup,
  GlIcon,
  GlBreadcrumb,
} from '@gitlab/ui';
import { __, s__ } from '~/locale';
import { sidebarState, JS_TOGGLE_EXPAND_CLASS } from '~/super_sidebar/constants';
import SuperSidebarToggle from '~/super_sidebar/components/super_sidebar_toggle.vue';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';
import SingleChoiceSelector from '~/vue_shared/components/single_choice_selector.vue';
import SingleChoiceSelectorItem from '~/vue_shared/components/single_choice_selector_item.vue';
import ClipboardButton from '~/vue_shared/components/clipboard_button.vue';

import NewProjectDestinationSelect from './new_project_destination_select.vue';

const OPTIONS = {
  blank: {
    key: 'blank',
    name: 'blank_project',
    selector: '#blank-project-pane',
    title: s__('ProjectsNew|Create blank project'),
    description: s__(
      'ProjectsNew|Create a blank project to store your files, plan your work, and collaborate on code, among other things.',
    ),
  },
  template: {
    key: 'template',
    name: 'create_from_template',
    selector: '#create-from-template-pane',
    title: s__('ProjectsNew|Create from template'),
    description: s__(
      'ProjectsNew|Create a project pre-populated with the necessary files to get you started quickly.',
    ),
  },
  ci: {
    key: 'ci',
    name: 'cicd_for_external_repo',
    selector: '#ci-cd-project-pane',
    title: s__('ProjectsNew|Run CI/CD for external repository'),
    description: s__('ProjectsNew|Connect your external repository to GitLab CI/CD.'),
  },
  import: {
    key: 'import',
    name: 'import_project',
    selector: '#import-project-pane',
    title: s__('ProjectsNew|Import project'),
    description: s__(
      'ProjectsNew|Migrate your data from an external source like GitHub, Bitbucket, or another instance of GitLab.',
    ),
    disabledMessage: s__(
      'ProjectsNew|Contact an administrator to enable options for importing your project',
    ),
  },
  transfer: {
    key: 'transfer',
    name: 'transfer_project',
    selector: '#transfer-project-pane',
    title: s__('ProjectsNew|Direct transfer projects with a top-level Group'),
    description: s__('ProjectsNew|Migrate your data from another GitLab instance.'),
    disabledMessage: s__('ProjectsNew|Available only for projects within groups'),
  },
};

export default {
  components: {
    GlButton,
    GlButtonGroup,
    GlFormInputGroup,
    GlFormGroup,
    GlIcon,
    GlBreadcrumb,
    MultiStepFormTemplate,
    SingleChoiceSelector,
    SingleChoiceSelectorItem,
    SuperSidebarToggle,
    ClipboardButton,
    NewProjectDestinationSelect,
  },
  props: {
    rootPath: {
      type: String,
      required: true,
    },
    projectsUrl: {
      type: String,
      required: false,
      default: null,
    },
    parentGroupUrl: {
      type: String,
      required: false,
      default: null,
    },
    parentGroupName: {
      type: String,
      required: false,
      default: null,
    },
    hasErrors: {
      type: Boolean,
      required: false,
      default: false,
    },
    isCiCdAvailable: {
      type: Boolean,
      required: false,
      default: false,
    },
    canImportProjects: {
      type: Boolean,
      required: false,
      default: true,
    },
    importSourcesEnabled: {
      type: Boolean,
      required: false,
      default: true,
    },
    namespaceFullPath: {
      type: String,
      required: false,
      default: null,
    },
    namespaceId: {
      type: String,
      required: false,
      default: null,
    },
    userNamespaceId: {
      type: String,
      required: false,
      default: null,
    },
    trackLabel: {
      type: String,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      selectedNamespace: this.namespaceId ? this.namespaceId : this.userNamespaceId,
    };
  },
  computed: {
    initialBreadcrumbs() {
      const breadcrumbs = this.parentGroupUrl
        ? [{ text: this.parentGroupName, href: this.parentGroupUrl }]
        : [
            { text: s__('Navigation|Your work'), href: this.rootPath },
            { text: s__('ProjectsNew|Projects'), href: this.projectsUrl },
          ];
      breadcrumbs.push({ text: s__('ProjectsNew|New project'), href: '#' });
      return breadcrumbs;
    },
    breadcrumbs() {
      return this.activePanel
        ? [
            ...this.initialBreadcrumbs,
            {
              text: this.activePanel.title,
              href: `#${this.activePanel.name}`,
            },
          ]
        : this.initialBreadcrumbs;
    },
    showSuperSidebarToggle() {
      return sidebarState.isCollapsed;
    },
    isPersonalProject() {
      return this.selectedNamespace == this.userNamespaceId;
    },
  },
  methods: {
    choosePersonalNamespace() {
      this.selectedNamespace = this.userNamespaceId;
    },
    chooseGroupNamespace() {
      this.selectedNamespace = null;
    },
  },
  OPTIONS,
  JS_TOGGLE_EXPAND_CLASS,
};
</script>

<template>
  <div>
    <div class="top-bar-fixed container-fluid" data-testid="top-bar">
      <div
        class="top-bar-container gl-flex gl-items-center gl-border-b-1 gl-border-b-default gl-border-b-solid"
      >
        <super-sidebar-toggle
          v-if="showSuperSidebarToggle"
          class="gl-mr-2"
          :class="$options.JS_TOGGLE_EXPAND_CLASS"
        />
        <gl-breadcrumb :items="breadcrumbs" data-testid="breadcrumb-links" class="gl-grow" />
      </div>
    </div>

    <multi-step-form-template :title="__('Create new project')" :current-step="1">
      <template #form>
        <gl-form-group :label="s__('ProjectNew|What do you want to create?')">
          <gl-button-group class="gl-w-full">
            <gl-button
              category="primary"
              variant="default"
              size="medium"
              :selected="isPersonalProject"
              @click="choosePersonalNamespace"
              class="gl-w-full"
              data-testid="personal-namespace-button"
            >
              A personal project
            </gl-button>
            <gl-button
              category="primary"
              variant="default"
              size="medium"
              :selected="!isPersonalProject"
              @click="chooseGroupNamespace"
              class="gl-w-full"
              data-testid="group-namespace-button"
            >
              A project within a group
            </gl-button>
          </gl-button-group>
        </gl-form-group>

        <gl-form-group v-if="!isPersonalProject" :label="s__('ProjectsNew|Choose a group')">
          <new-project-destination-select
            :namespaceFullPath="namespaceFullPath"
            :namespaceId="namespaceId"
            :userNamespaceId="userNamespaceId"
            :trackLabel="trackLabel"
            :rootUrl="rootUrl"
            data-testid="group-selector"
          />
        </gl-form-group>

        <single-choice-selector checked="blank_project">
          <single-choice-selector-item
            :value="$options.OPTIONS.blank.name"
            :title="$options.OPTIONS.blank.title"
            :description="$options.OPTIONS.blank.description"
            key="blank"
            name="blank_project"
            selector="#blank-project-pane"
          />
          <single-choice-selector-item
            :value="$options.OPTIONS.template.name"
            :title="$options.OPTIONS.template.title"
            :description="$options.OPTIONS.template.description"
            key="template"
            name="create_from_template"
            selector="#create-from-template-pane"
          />
          <single-choice-selector-item
            v-if="canImportProjects && importSourcesEnabled"
            :value="$options.OPTIONS.ci.name"
            :title="$options.OPTIONS.ci.title"
            :description="$options.OPTIONS.ci.description"
            key="ci"
            name="cicd_for_external_repo"
            selector="#ci-cd-project-pane"
          />
          <single-choice-selector-item
            v-if="isCiCdAvailable"
            :value="$options.OPTIONS.import.name"
            :description="$options.OPTIONS.import.description"
            key="import"
            name="import_project"
            selector="#import-project-pane"
          >
            {{ $options.OPTIONS.import.title }}
            <div class="gl-flex gl-gap-2">
              <gl-icon name="tanuki" />
              <gl-icon name="github" />
              <gl-icon name="bitbucket" />
              <gl-icon name="gitea" />
            </div>
          </single-choice-selector-item>
          <single-choice-selector-item
            :value="$options.OPTIONS.transfer.name"
            :title="$options.OPTIONS.transfer.title"
            :description="$options.OPTIONS.transfer.description"
            :disabled="true"
            :disabled-message="$options.OPTIONS.transfer.disabledMessage"
            key="transfer"
            name="transfer_project"
            selector="#transfer-project-pane"
          />
        </single-choice-selector>
      </template>
    </multi-step-form-template>
  </div>
</template>
