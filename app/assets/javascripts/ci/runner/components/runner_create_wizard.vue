<script>
import { LINUX_PLATFORM } from '../constants';
import RunnerCreateWizardPlatform from './runner_create_wizard_platform.vue';

export default {
  name: 'RunnerCreateWizard',
  components: {
    RunnerCreateWizardPlatform,
  },
  props: {
    title: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      selectedPlatform: LINUX_PLATFORM,
      currentStep: 1,
    };
  },
  methods: {
    onSelectPlatform(platform) {
      this.selectedPlatform = platform;
    },
    onNext() {
      this.currentStep += 1;
    },
  },
};
</script>
<template>
  <runner-create-wizard-platform
    v-if="currentStep === 1"
    :selected-platform="selectedPlatform"
    :title="title"
    @next="onNext"
    @onSelectPlatform="onSelectPlatform"
  />
</template>
