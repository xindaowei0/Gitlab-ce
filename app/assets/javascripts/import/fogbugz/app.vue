<script>
import { GlButton, GlFormGroup, GlFormInput } from '@gitlab/ui';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';

export default {
  components: {
    GlButton,
    GlFormGroup,
    GlFormInput,
    MultiStepFormTemplate,
  },
  props: {
    backButtonPath: {
      type: String,
      required: true,
    },
  },
};
</script>

<template>
  <multi-step-form-template
    :title="s__('ProjectsNew|Import projects from FogBugz')"
    :current-step="3"
    :steps-total="4"
  >
    <template #form>
      <gl-form-group :label="__('FogBugz URL')">
        <gl-form-input
          id="uri"
          name="uri"
          required
          :placeholder="__('https://mycompany.fogbugz.com')"
        />
      </gl-form-group>
      <gl-form-group :label="__('Email')">
        <gl-form-input id="email" name="email" required :placeholder="__('Your email')" />
      </gl-form-group>
      <gl-form-group :label="__('Password')">
        <gl-form-input
          id="password"
          name="password"
          required
          type="password"
          :placeholder="__('Your password')"
        />
      </gl-form-group>
    </template>
    <template #back>
      <gl-button type="submit" category="primary" variant="default" :href="backButtonPath">
        {{ __('Go back') }}
      </gl-button>
    </template>
    <template #next>
      <gl-button type="submit" category="primary" variant="confirm">
        {{ __('Next step') }}
      </gl-button>
    </template>
  </multi-step-form-template>
</template>
