<script>
import { GlButton } from '@gitlab/ui';
import csrf from '~/lib/utils/csrf';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';
import FormFields from './form_fields.vue';

export default {
  components: {
    GlButton,
    MultiStepFormTemplate,
    FormFields,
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
  csrf,
};
</script>

<template>
  <multi-step-form-template :title="option.title" :current-step="2" :steps-total="2">
    <template #form>
      <form-fields :namespace="namespace" />

      <!-- TODO: add Project Configuration and Experimental features -->

      <!-- here should be two checkboxes from JiHu, see details in https://jihulab.com/gitlab-cn/gitlab/-/merge_requests/675 -->
    </template>
    <template #next>
      <gl-button
        category="primary"
        variant="confirm"
        :disabled="true"
        data-testid="create-project-button"
        @click="$emit('create-project')"
      >
        {{ __('Create project') }}
      </gl-button>
    </template>
    <template #back>
      <gl-button
        category="primary"
        data-testid="create-project-back-button"
        variant="default"
        @click="$emit('back')"
      >
        {{ __('Go back') }}
      </gl-button>
    </template>
  </multi-step-form-template>
</template>
