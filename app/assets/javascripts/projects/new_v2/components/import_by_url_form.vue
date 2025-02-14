<script>
import { GlButton } from '@gitlab/ui';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';

export default {
  components: {
    GlButton,
    MultiStepFormTemplate,
  },
};
</script>

<template>
  <multi-step-form-template :title="__('Import repository by URL')" :current-step="3">
    <template #next>
      <gl-button category="primary" variant="confirm" :disabled="true">
        {{ __('Create form') }}
      </gl-button>
    </template>
    <template #back>
      <gl-button category="primary" variant="default" @click="$emit('back')">
        {{ __('Go back') }}
      </gl-button>
    </template>
  </multi-step-form-template>
</template>
