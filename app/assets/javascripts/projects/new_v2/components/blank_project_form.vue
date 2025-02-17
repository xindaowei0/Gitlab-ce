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
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';
import MultipleChoiceSelector from '~/vue_shared/components/multiple_choice_selector.vue';
import MultipleChoiceSelectorItem from '~/vue_shared/components/multiple_choice_selector_item.vue';
import SingleChoiceSelector from '~/vue_shared/components/single_choice_selector.vue';
import SingleChoiceSelectorItem from '~/vue_shared/components/single_choice_selector_item.vue';
import {
  PROJECT_VISIBILITY_TYPE,
  VISIBILITY_LEVEL_LABELS,
  VISIBILITY_TYPE_ICON,
  VISIBILITY_LEVELS_INTEGER_TO_STRING,
} from '~/visibility_level/constants';
import { DEPLOYMENT_TARGET_SELECTIONS, K8S_OPTION } from '../constants';
import NewProjectDestinationSelect from './project_destination_select.vue';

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
  inject: [
    'rootPath',
    'deplymentTarget',
    'displaySha256Repository',
    'availableVisibilityLevels',
    'visibilityLevel',
  ],
  props: {
    option: {
      type: Object,
      required: false,
      default: () => ({}),
    },
    namespaceId: {
      type: String,
      required: true,
    },
    namespaceFullPath: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      selectedTarget: null,
      namespaceVisibility: this.visibilityLevel,
    };
  },
  computed: {
    isK8sOptionSelected() {
      return this.selectedTarget === K8S_OPTION.value;
    },
    visibilityLevelsOptions() {
      const visibilityList = this.availableVisibilityLevels
        .substring(1, this.availableVisibilityLevels.length - 1)
        .split(', ');

      return visibilityList.map((item) => {
        const stringValue = VISIBILITY_LEVELS_INTEGER_TO_STRING[item];
        return {
          label: VISIBILITY_LEVEL_LABELS[stringValue],
          description: PROJECT_VISIBILITY_TYPE[stringValue],
          icon: VISIBILITY_TYPE_ICON[stringValue],
          value: item,
        };
      });
    },
    defaultVisibilityLevel() {
      return this.namespaceVisibility;
    },
  },
  methods: {
    updateSlug() {
      this.$refs.projectSlug.$el.value = kebabCase(this.$refs.projectName.$el.value);
    },
  },
  helpPageUrlK8s: helpPagePath('user/clusters/agent/_index'),
  helpPageUrlSast: helpPagePath('user/application_security/sast/_index.md'),
  csrf,
  K8S_OPTION,
  DEPLOYMENT_TARGET_SELECTIONS,
};
</script>

<template>
  <form method="post" action="/projects">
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
        >
          <gl-form-input
            id="name"
            ref="projectName"
            name="project[name]"
            required
            :placeholder="s__('ProjectsNew|My awesome project')"
            @keyup="updateSlug"
          />
        </gl-form-group>

        <div class="gl-flex gl-flex-col gl-gap-4 sm:gl-flex-row">
          <gl-form-group
            :label="s__('ProjectsNew|Choose a group')"
            class="gl-w-full"
            label-for="namespace"
          >
            <new-project-destination-select
              toggle-aria-labelled-by="namespace"
              :namespace-id="namespaceId"
              :namespace-full-path="namespaceFullPath"
              :root-url="rootPath"
            />
          </gl-form-group>

          <div class="gl-mt-2 gl-hidden gl-pt-6 sm:gl-block">{{ __('/') }}</div>

          <gl-form-group
            :label="s__('ProjectsNew|Project slug')"
            label-for="path"
            class="gl-w-full"
          >
            <gl-form-input
              id="path"
              ref="projectSlug"
              name="path"
              required
              :placeholder="s__('ProjectsNew|my-awesome-project')"
              data-testid="project-slug"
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
            class="input-lg"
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
          <single-choice-selector :checked="defaultVisibilityLevel">
            <single-choice-selector-item
              v-for="{ label, description, icon, value } in visibilityLevelsOptions"
              :key="value"
              :value="value"
              :description="description"
            >
              <gl-icon :name="icon" />
              {{ label }}
            </single-choice-selector-item>
          </single-choice-selector>
        </gl-form-group>

        <gl-form-group :label="s__('ProjectsNew|Project Configuration')">
          <multiple-choice-selector>
            <multiple-choice-selector-item
              value="project[initialize_with_readme]"
              :title="s__('ProjectsNew|Initialize repository with a README')"
              :description="
                s__(
                  'ProjectsNew|Allows you to immediately clone this project’s repository. Skip this if you plan to push up an existing repository.',
                )
              "
            />
            <multiple-choice-selector-item
              value="project[initialize_with_sast]"
              :title="s__('ProjectsNew|Enable Static Application Security Testing (SAST)')"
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
              </template>
            </multiple-choice-selector-item>
            <multiple-choice-selector-item
              v-if="displaySha256Repository"
              value="project[use_sha256_repository]"
              :description="
                s__(
                  'ProjectsNew|Might break existing functionality with other repositories or APIs. It is not possible to change SHA-256 repositories back to the default SHA-1 hashing algorithm.',
                )
              "
            >
              {{ s__('ProjectsNew|Use SHA-256 for repository hashing algorithm') }}
              <gl-experiment-badge />
            </multiple-choice-selector-item>
          </multiple-choice-selector>
        </gl-form-group>
      </template>

      <template #next>
        <gl-button category="primary" variant="confirm" type="submit">
          {{ __('Create project') }}
        </gl-button>
      </template>
      <template #back>
        <gl-button category="primary" variant="default" @click="$emit('back')">
          {{ __('Go back') }}
        </gl-button>
      </template>
    </multi-step-form-template>
  </form>
</template>
