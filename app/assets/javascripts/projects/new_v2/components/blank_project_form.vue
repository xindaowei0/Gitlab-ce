<script>
import {
  GlFormGroup,
  GlFormSelect,
  GlButton,
  GlFormInput,
  GlLink,
  GlSprintf,
  GlExperimentBadge,
  GlIcon,
} from '@gitlab/ui';
import { kebabCase } from 'lodash';
import csrf from '~/lib/utils/csrf';
import { helpPagePath } from '~/helpers/help_page_helper';
import validation from '~/vue_shared/directives/validation';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';
import MultipleChoiceSelector from '~/vue_shared/components/multiple_choice_selector.vue';
import MultipleChoiceSelectorItem from '~/vue_shared/components/multiple_choice_selector_item.vue';
import SingleChoiceSelector from '~/vue_shared/components/single_choice_selector.vue';
import SingleChoiceSelectorItem from '~/vue_shared/components/single_choice_selector_item.vue';
import {
  PROJECT_VISIBILITY_TYPE,
  VISIBILITY_LEVEL_LABELS,
  VISIBILITY_LEVEL_PRIVATE_INTEGER,
  VISIBILITY_TYPE_ICON,
  VISIBILITY_LEVELS_INTEGER_TO_STRING,
} from '~/visibility_level/constants';
import { DEPLOYMENT_TARGET_SELECTIONS, K8S_OPTION } from '../form_constants';
import NewProjectDestinationSelect from './project_destination_select.vue';

const feedbackMap = {
  valueMissing: {
    isInvalid: (el) => el.validity?.valueMissing,
  },
};

const initFormField = ({ value = null, required = true } = {}) => ({
  value,
  required,
  state: null,
  feedback: null,
});

export default {
  components: {
    GlFormGroup,
    GlFormSelect,
    GlButton,
    GlFormInput,
    GlLink,
    GlSprintf,
    GlExperimentBadge,
    GlIcon,
    MultiStepFormTemplate,
    MultipleChoiceSelector,
    MultipleChoiceSelectorItem,
    SingleChoiceSelector,
    SingleChoiceSelectorItem,
    NewProjectDestinationSelect,
  },
  directives: {
    validation: validation(feedbackMap),
  },
  inject: {
    deplymentTarget: {
      default: null,
    },
    displaySha256Repository: {
      default: null,
    },
    allVisibilityLevels: {
      default: null,
    },
    formPath: {
      default: null,
    },
    restrictedVisibilityLevels: {
      default: null,
    },
    userNamespaceFullPath: {
      default: null,
    },
  },
  props: {
    option: {
      type: Object,
      required: false,
      default: () => ({}),
    },
    namespace: {
      type: Object,
      required: true,
    },
  },
  data() {
    const form = {
      state: false,
      showValidation: false,
      fields: {
        'project[name]': initFormField(),
        'project[path]': initFormField(),
      },
    };
    return {
      form,
      selectedNamespace: this.namespace,
      selectedTarget: null,
      configurationReadme: true,
      configurationSast: false,
      configurationSha256: false,
    };
  },
  computed: {
    isK8sOptionSelected() {
      return this.selectedTarget === K8S_OPTION.value;
    },
    visibilityLevelsOptions() {
      const visibilityList = this.allVisibilityLevels
        .substring(1, this.allVisibilityLevels.length - 1)
        .split(', ');
      const restrictedLevels = this.restrictedVisibilityLevels
        .substring(1, this.restrictedVisibilityLevels.length - 1)
        .split(', ');

      return visibilityList.map((item) => {
        const levelNumber = Number(item);
        const LevelName = VISIBILITY_LEVELS_INTEGER_TO_STRING[levelNumber];
        let ifRestricted = false;

        if (restrictedLevels.find((level) => level === item)) ifRestricted = true;
        else if (this.namespace.isPersonal) ifRestricted = false;
        else ifRestricted = levelNumber > this.selectedNamespace.visibility;

        return {
          title: VISIBILITY_LEVEL_LABELS[LevelName],
          description: PROJECT_VISIBILITY_TYPE[LevelName],
          icon: VISIBILITY_TYPE_ICON[LevelName],
          value: String(levelNumber),
          level: levelNumber,
          disabled: ifRestricted,
          id: `project_visibility_level_${levelNumber}`,
        };
      });
    },
  },
  methods: {
    updateSlug() {
      this.form.fields['project[path]'].value = kebabCase(this.form.fields['project[name]'].value);
    },
    onSelectNamespace(newNamespace) {
      this.selectedNamespace.visibility =
        newNamespace.visibility || VISIBILITY_LEVEL_PRIVATE_INTEGER;
      this.selectedNamespace.isPersonal = newNamespace.fullPath === this.userNamespaceFullPath;
      this.selectedNamespace.id = newNamespace.id;
      this.selectedNamespace.fullPath = newNamespace.fullPath;
    },
    onSubmit() {
      if (!this.form.state) {
        this.form.showValidation = true;
        return;
      }

      this.$refs.form.submit();
    },
    // MultipleChoiceSelectorItem component uses GlCheckbox
    // GlCheckbox doesn't allow to pass input names
    // This is a workaround to use a hidden input field and sync its value with checkboxes
    checkReadme() {
      this.configurationReadme = this.$refs.readme.$el.querySelector(
        'input.custom-control-input',
      ).checked;
    },
    checkSast() {
      this.configurationSast = this.$refs.sast.$el.querySelector(
        'input.custom-control-input',
      ).checked;
    },
    checkSha256() {
      this.configurationSha256 = this.$refs.sha256.$el.querySelector(
        'input.custom-control-input',
      ).checked;
    },
  },
  helpPageUrlK8s: helpPagePath('user/clusters/agent/_index'),
  helpPageUrlSast: helpPagePath('user/application_security/sast/_index.md'),
  projectConfigurationDefaultOptions: ['readme'],
  csrf,
  K8S_OPTION,
  DEPLOYMENT_TARGET_SELECTIONS,
};
</script>

<template>
  <form ref="form" method="post" action="/projects" @submit.prevent="onSubmit">
    <input :value="$options.csrf.token" type="hidden" name="authenticity_token" />
    <input :value="false" type="hidden" name="project[ci_cd_only]" />

    <multi-step-form-template :title="option.title" :current-step="2" :steps-total="2">
      <template #form>
        <gl-form-group
          :label="s__('ProjectsNew|Project name')"
          label-for="name"
          :description="
            s__(
              'ProjectsNew|Must start with a lowercase or uppercase letter, digit, emoji, or underscore. Can also contain dots, pluses, dashes, or spaces.',
            )
          "
          :invalid-feedback="form.fields['project[name]'].feedback"
          data-testid="project-name-group"
        >
          <gl-form-input
            id="name"
            v-model="form.fields['project[name]'].value"
            v-validation:[form.showValidation]
            :validation-message="s__('ProjectsNew|Please enter project name.')"
            :state="form.fields['project[name]'].state"
            name="project[name]"
            required
            :placeholder="s__('ProjectsNew|My awesome project')"
            data-testid="project-name-input"
            @keyup="updateSlug"
          />
        </gl-form-group>

        <div class="gl-flex gl-flex-col gl-gap-4 sm:gl-flex-row">
          <gl-form-group
            :label="s__('ProjectsNew|Choose a group')"
            class="sm:gl-w-1/2"
            label-for="namespace"
            :invalid-feedback="
              s__('ProjectsNew|Pick a group or namespace where you want to create this project.')
            "
            :state="selectedNamespace.id !== null"
            data-testid="project-namespace-group"
          >
            <new-project-destination-select
              toggle-aria-labelled-by="namespace"
              :namespace-id="selectedNamespace.id"
              :namespace-full-path="selectedNamespace.fullPath"
              @onSelectNamespace="onSelectNamespace"
            />
          </gl-form-group>

          <div class="gl-mt-2 gl-hidden gl-pt-6 sm:gl-block">{{ __('/') }}</div>

          <gl-form-group
            :label="s__('ProjectsNew|Project slug')"
            label-for="project[path]"
            class="sm:gl-w-1/2"
            :invalid-feedback="form.fields['project[path]'].feedback"
            data-testid="project-slug-group"
          >
            <gl-form-input
              id="project[path]"
              v-model="form.fields['project[path]'].value"
              v-validation:[form.showValidation]
              :validation-message="s__('ProjectsNew|Please enter project slug.')"
              :state="form.fields['project[path]'].state"
              name="project[path]"
              required
              :placeholder="s__('ProjectsNew|my-awesome-project')"
              data-testid="project-slug-input"
            />
          </gl-form-group>
        </div>

        <gl-form-group
          :label="s__('Deployment Target|Project deployment target (optional)')"
          label-for="deployment-target-select"
        >
          <gl-form-select
            id="deployment-target-select"
            v-model="selectedTarget"
            :options="$options.DEPLOYMENT_TARGET_SELECTIONS"
            class="gl-w-full"
          >
            <template #first>
              <option :value="null" disabled>
                {{ s__('Deployment Target|Select the deployment target') }}
              </option>
            </template>
          </gl-form-select>

          <template v-if="isK8sOptionSelected" #description>
            <gl-sprintf
              :message="
                s__(
                  'Deployment Target|%{linkStart}How to provision or deploy to Kubernetes clusters from GitLab?%{linkEnd}',
                )
              "
            >
              <template #link="{ content }">
                <gl-link
                  :href="$options.helpPageUrlK8s"
                  data-track-action="visit_docs"
                  data-track-label="new_project_deployment_target"
                  >{{ content }}</gl-link
                >
              </template>
            </gl-sprintf>
          </template>
        </gl-form-group>

        <gl-form-group :label="s__('ProjectsNew|Visibility Level')">
          <single-choice-selector
            :checked="String(selectedNamespace.visibility)"
            name="project[visibility_level]"
          >
            <single-choice-selector-item
              v-for="{ title, description, icon, value, disabled, id } in visibilityLevelsOptions"
              :id="id"
              :key="value"
              :value="value"
              :description="description"
              :disabled="disabled"
            >
              <gl-icon :name="icon" />
              {{ title }}
            </single-choice-selector-item>
          </single-choice-selector>
        </gl-form-group>

        <gl-form-group :label="s__('ProjectsNew|Project Configuration')">
          <multiple-choice-selector :selected="$options.projectConfigurationDefaultOptions">
            <multiple-choice-selector-item
              ref="readme"
              value="readme"
              :title="s__('ProjectsNew|Initialize repository with a README')"
              @click.native="checkReadme"
            >
              <template #description>
                {{
                  s__(
                    'ProjectsNew|Allows you to immediately clone this project’s repository. Skip this if you plan to push up an existing repository.',
                  )
                }}
                <input
                  type="checkbox"
                  name="project[initialize_with_readme]"
                  class="gl-hidden"
                  :checked="configurationReadme"
                />
              </template>
            </multiple-choice-selector-item>
            <multiple-choice-selector-item
              ref="sast"
              value="sast"
              :title="s__('ProjectsNew|Enable Static Application Security Testing (SAST)')"
              @click.native="checkSast"
            >
              <template #description>
                <gl-sprintf
                  :message="
                    s__(
                      'ProjectsNew|Analyze your source code for known security vulnerabilities. %{linkStart}Learn more.%{linkEnd}',
                    )
                  "
                >
                  <template #link="{ content }">
                    <gl-link :href="$options.helpPageUrlSast">{{ content }}</gl-link>
                  </template>
                </gl-sprintf>
                <input
                  type="checkbox"
                  name="project[initialize_with_sast]"
                  class="gl-hidden"
                  :checked="configurationSast"
                />
              </template>
            </multiple-choice-selector-item>
            <multiple-choice-selector-item
              v-if="displaySha256Repository"
              ref="sha256"
              value="sha256"
              :description="
                s__(
                  'ProjectsNew|Might break existing functionality with other repositories or APIs. It is not possible to change SHA-256 repositories back to the default SHA-1 hashing algorithm.',
                )
              "
              @click.native="checkSha256"
            >
              {{ s__('ProjectsNew|Use SHA-256 for repository hashing algorithm') }}
              <gl-experiment-badge />
              <input
                type="checkbox"
                name="project[use_sha256_repository]"
                class="gl-hidden"
                :checked="configurationSha256"
              />
            </multiple-choice-selector-item>
          </multiple-choice-selector>
        </gl-form-group>

        <!-- here should be two checkboxes from JiHu, see details in https://jihulab.com/gitlab-cn/gitlab/-/merge_requests/675 -->
      </template>

      <template #next>
        <gl-button
          category="primary"
          variant="confirm"
          type="submit"
          data-testid="create-project-button"
          @click.prevent="onSubmit"
        >
          {{ __('Create project') }}
        </gl-button>
      </template>
      <template #back>
        <gl-button
          category="primary"
          variant="default"
          data-testid="create-project-back-button"
          @click="$emit('back')"
        >
          {{ __('Go back') }}
        </gl-button>
      </template>
    </multi-step-form-template>
  </form>
</template>
