<script>
import DOCKER_LOGO_URL from '@gitlab/svgs/dist/illustrations/third-party-logos/ci_cd-template-logos/docker.png';
import LINUX_LOGO_URL from '@gitlab/svgs/dist/illustrations/third-party-logos/linux.svg?url';
import KUBERNETES_LOGO_URL from '@gitlab/svgs/dist/illustrations/logos/kubernetes.svg?url';
import { GlButton, GlFormGroup } from '@gitlab/ui';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';
import SingleChoiceSelector from '~/vue_shared/components/single_choice_selector.vue';
import SingleChoiceSelectorItem from '~/vue_shared/components/single_choice_selector_item.vue';

import {
  LINUX_PLATFORM,
  MACOS_PLATFORM,
  WINDOWS_PLATFORM,
  DOCKER_HELP_URL,
  KUBERNETES_HELP_URL,
  GOOGLE_CLOUD_PLATFORM,
  GOOGLE_KUBERNETES_ENGINE,
  DOCKER_CONTAINER,
  KUBERNETES_CONTAINER,
} from '../constants';

export default {
  components: {
    GlButton,
    GlFormGroup,
    MultiStepFormTemplate,
    SingleChoiceSelector,
    SingleChoiceSelectorItem,
  },
  props: {
    selectedPlatform: {
      type: String,
      required: true,
    },
    title: {
      type: String,
      required: true,
    },
  },
  methods: {
    onPlatformChange(value) {
      this.$emit('onSelectPlatform', value);
    },
  },
  LINUX_PLATFORM,
  LINUX_LOGO_URL,
  MACOS_PLATFORM,
  WINDOWS_PLATFORM,
  DOCKER_HELP_URL,
  DOCKER_LOGO_URL,
  KUBERNETES_HELP_URL,
  KUBERNETES_LOGO_URL,
  GOOGLE_CLOUD_PLATFORM,
  GOOGLE_KUBERNETES_ENGINE,
  DOCKER_CONTAINER,
  KUBERNETES_CONTAINER,
};
</script>
<template>
  <multi-step-form-template :title="title" :current-step="1" :steps-total="3">
    <template #form>
      <gl-form-group
        :label="s__('Runners|Choose a platform')"
        label-for="runner-platform"
        invalid-feedback="Choose a platform"
      >
        <single-choice-selector :checked="selectedPlatform" @change="onPlatformChange">
          <single-choice-selector-item :value="$options.LINUX_PLATFORM" title="Linux" />
          <single-choice-selector-item :value="$options.MACOS_PLATFORM" title="macOS" />
          <single-choice-selector-item :value="$options.WINDOWS_PLATFORM" title="Windows" />
          <single-choice-selector-item
            :value="$options.GOOGLE_CLOUD_PLATFORM"
            title="Google Cloud"
          />
          <single-choice-selector-item :value="$options.DOCKER_CONTAINER" title="Docker" />
          <single-choice-selector-item :value="$options.KUBERNETES_CONTAINER" title="Kubernetes" />
        </single-choice-selector>
      </gl-form-group>
    </template>
    <template #next>
      <gl-button
        category="primary"
        variant="confirm"
        data-testid="new-runner-next-button"
        @click="$emit('next')"
      >
        {{ __('Next step') }}
      </gl-button>
    </template>
  </multi-step-form-template>
</template>
