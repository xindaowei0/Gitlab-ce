<script>
import { GlButton } from '@gitlab/ui';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';

export default {
  components: {
    GlButton,
    MultiStepFormTemplate,
  },
  props: {
    title: {
      type: String,
      required: true,
    },
  },
  methods: {
    goToFirstStep() {
      this.$parent.goToFirstStep();
    },
  },
};
</script>

<template>
  <multi-step-form-template :title="title" :current-step="2" :total-steps="2">
    <template #next>
      <gl-button category="primary" variant="confirm" size="medium" :disabled="true">
        {{ __('Create project') }}
      </gl-button>
    </template>
    <template #back>
      <gl-button category="primary" variant="default" size="medium" @click="goToFirstStep()">
        {{ __('Go back') }}
      </gl-button>
    </template>
  </multi-step-form-template>
</template>
