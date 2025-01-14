<script>
import { GlSprintf } from '@gitlab/ui';
import { __ } from '~/locale';

export const i18n = {
  stepXOfNSteps: __('Step %{thisStep} of %{stepsNumber}'),
  stepX: __('Step %{thisStep}'),
};

export default {
  name: 'MultiStepFormTemplate',
  i18n,
  components: {
    GlSprintf,
  },
  props: {
    title: {
      type: String,
      required: true,
    },
    thisStep: {
      type: Number,
      required: true,
    },
    stepsNumber: {
      type: Number,
      required: false,
      default: null,
    },
  },
};
</script>
<template>
  <div class="multi-step-form gl-mx-auto gl-pt-8">
    <h1 class="multi-step-form-title gl-heading-1 gl-mb-3 gl-mt-0 gl-text-center">{{ title }}</h1>
    <p class="multi-step-form-steps gl-m-0 gl-text-center">
      <gl-sprintf v-if="stepsNumber > 0" :message="$options.i18n.stepXOfNSteps">
        <template #thisStep>{{ thisStep }}</template>
        <template #stepsNumber>{{ stepsNumber }}</template>
      </gl-sprintf>
      <gl-sprintf v-else :message="$options.i18n.stepX">
        <template #thisStep>{{ thisStep }}</template>
      </gl-sprintf>
    </p>
    <div class="multi-step-form-content gl-mt-7">
      <slot name="form"></slot>
    </div>
    <div
      v-if="$scopedSlots.back || $scopedSlots.next"
      class="multi-step-form-action gl-mt-6 gl-flex gl-justify-center gl-gap-3"
    >
      <slot name="back"></slot>
      <slot name="next"></slot>
    </div>
    <div v-if="$scopedSlots.footer" class="multi-step-form-footer gl-mt-7">
      <slot name="footer"></slot>
    </div>
  </div>
</template>

<style>
.multi-step-form {
  max-width: 38rem;
}
</style>
