<script>
import { GlButton, GlFormGroup, GlFormInput, GlSprintf, GlLink } from '@gitlab/ui';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';

export default {
  components: {
    GlButton,
    GlFormGroup,
    GlFormInput,
    GlSprintf,
    GlLink,
    MultiStepFormTemplate,
  },
  props: {
    backButtonPath: {
      type: String,
      required: true,
    },
    namespaceId: {
      type: String,
      required: true,
    },
  },
};
</script>

<template>
  <multi-step-form-template
    :title="s__('ProjectsNew|Import projects from Gitea')"
    :current-step="3"
    :steps-total="4"
  >
    <template #form>
      <input
        id="namespace_id"
        type="hidden"
        name="namespace_id"
        autocomplete="off"
        :value="namespaceId"
      />
      <gl-form-group :label="s__('ProjectsNew|Gitea host URL')">
        <gl-form-input id="uri" name="uri" required :placeholder="__('https://gitea.com')" />
        <template #description>
          <gl-sprintf
            :message="
              s__(
                'GithubImport|Please enter your Gitea host URL and a %{linkStart}personal access token%{linkEnd}.',
              )
            "
          >
            <template #link="{ content }">
              <gl-link
                href="https://docs.gitea.io/en-us/api-usage/#authentication-via-the-api"
                target="_blank"
                >{{ content }}</gl-link
              >
            </template>
          </gl-sprintf>
        </template>
      </gl-form-group>
      <gl-form-group :label="__('Personal access token')">
        <gl-form-input
          id="personal_access_token"
          name="personal_access_token"
          required
          :placeholder="s__('ProjectsNew|e.g. 8d3f016698e...')"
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
