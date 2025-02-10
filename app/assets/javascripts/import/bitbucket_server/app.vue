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
    :title="s__('ProjectsNew|Import repositories from Bitbucket Server')"
    :current-step="3"
    :steps-total="4"
  >
    <template #form>
      <gl-form-group :label="__('Bitbucket Server URL')">
        <gl-form-input
          id="bitbucket_server_url"
          name="bitbucket_server_url"
          required
          :placeholder="__('https://your-bitbucket-server')"
        />
      </gl-form-group>
      <gl-form-group :label="__('Username')">
        <gl-form-input
          id="bitbucket_server_username"
          name="bitbucket_server_username"
          required
          :placeholder="__('username')"
        />
      </gl-form-group>
      <gl-form-group :label="__('Password/Personal access token')">
        <gl-form-input
          id="personal_access_token"
          name="personal_access_token"
          required
          :placeholder="__('e.g. 8d3f016698e...')"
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
