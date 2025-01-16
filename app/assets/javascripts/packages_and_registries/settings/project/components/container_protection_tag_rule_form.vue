<script>
import {
  GlAlert,
  GlButton,
  GlFormGroup,
  GlForm,
  GlFormInput,
  GlFormSelect,
  GlLink,
  GlSprintf,
} from '@gitlab/ui';
import createProtectionTagRuleMutation from '~/packages_and_registries/settings/project/graphql/mutations/create_container_protection_tag_rule.mutation.graphql';
import { s__, __ } from '~/locale';

const GRAPHQL_ACCESS_LEVEL_VALUE_MAINTAINER = 'MAINTAINER';
const GRAPHQL_ACCESS_LEVEL_VALUE_OWNER = 'OWNER';
const GRAPHQL_ACCESS_LEVEL_VALUE_ADMIN = 'ADMIN';

export default {
  components: {
    GlAlert,
    GlButton,
    GlForm,
    GlFormGroup,
    GlFormInput,
    GlFormSelect,
    GlLink,
    GlSprintf,
  },
  inject: ['projectPath'],
  i18n: {
    protectionRuleSavedErrorMessage: s__(
      'ContainerRegistry|Something went wrong while saving the protection rule.',
    ),
  },
  data() {
    return {
      protectionRuleFormData: {
        tagNamePattern: '',
        minimumAccessLevelForPush: GRAPHQL_ACCESS_LEVEL_VALUE_MAINTAINER,
        minimumAccessLevelForDelete: GRAPHQL_ACCESS_LEVEL_VALUE_MAINTAINER,
      },
      updateInProgress: false,
      alertErrorMessages: [],
      validated: false,
    };
  },
  computed: {
    trimmed() {
      return this.protectionRuleFormData.tagNamePattern.trim();
    },
    state() {
      return !this.validated || (this.trimmed.length > 0 && this.trimmed.length < 100);
    },
    invalidFeedback() {
      if (this.trimmed.length >= 100) {
        return s__('ContainerRegistry|Must be less than 100 characters.');
      }
      return s__('ContainerRegistry|This field is required.');
    },
    showLoadingIcon() {
      return this.updateInProgress;
    },
    isEmptyTagNamePattern() {
      return !this.protectionRuleFormData.tagNamePattern;
    },
    isFieldDisabled() {
      return this.showLoadingIcon;
    },
    createProtectionRuleMutationInput() {
      return {
        projectPath: this.projectPath,
        tagNamePattern: this.protectionRuleFormData.tagNamePattern,
        minimumAccessLevelForPush: this.protectionRuleFormData.minimumAccessLevelForPush,
        minimumAccessLevelForDelete: this.protectionRuleFormData.minimumAccessLevelForDelete,
      };
    },
  },
  methods: {
    submit() {
      this.validated = true;
      if (this.updateInProgress) {
        return false;
      }

      if (!this.state) {
        return false;
      }

      this.clearAlertErrorMessages();

      this.updateInProgress = true;
      return this.$apollo
        .mutate({
          mutation: createProtectionTagRuleMutation,
          variables: {
            input: this.createProtectionRuleMutationInput,
          },
        })
        .then(({ data }) => {
          const errorMessages = data?.createContainerProtectionTagRule?.errors ?? [];
          if (errorMessages?.length) {
            this.alertErrorMessages = Array.isArray(errorMessages)
              ? errorMessages
              : [errorMessages];
            return;
          }

          this.$emit('submit', data.createContainerProtectionTagRule.containerProtectionTagRule);
        })
        .catch((error) => {
          const errors = error.graphQLErrors;

          if (errors?.length) {
            this.alertErrorMessages = errors.map((e) => e.message);
          } else {
            this.alertErrorMessages = [this.$options.i18n.protectionRuleSavedErrorMessage];
          }
        })
        .finally(() => {
          this.updateInProgress = false;
        });
    },
    clearAlertErrorMessages() {
      this.alertErrorMessages = [];
    },
    cancelForm() {
      this.clearAlertErrorMessages();
      this.$emit('cancel');
    },
  },
  minimumAccessLevelOptions: [
    { value: GRAPHQL_ACCESS_LEVEL_VALUE_MAINTAINER, text: __('Maintainer') },
    { value: GRAPHQL_ACCESS_LEVEL_VALUE_OWNER, text: __('Owner') },
    { value: GRAPHQL_ACCESS_LEVEL_VALUE_ADMIN, text: __('Admin') },
  ],
};
</script>

<template>
  <gl-form @submit.prevent="submit" @reset="cancelForm">
    <gl-alert
      v-if="alertErrorMessages.length"
      class="gl-mb-5"
      variant="danger"
      @dismiss="clearAlertErrorMessages"
    >
      <div v-for="error in alertErrorMessages" :key="error">{{ error }}</div>
    </gl-alert>

    <gl-form-group
      :label="s__('ContainerRegistry|Protect container tags matching')"
      label-for="input-tag-name-pattern"
      :invalid-feedback="invalidFeedback"
      :state="state"
    >
      <gl-form-input
        id="input-tag-name-pattern"
        v-model="protectionRuleFormData.tagNamePattern"
        type="text"
        :disabled="isFieldDisabled"
        :state="state"
        @change="validated = true"
      />
      <template #description>
        <gl-sprintf
          :message="
            s__(
              'ContainerRegistry|Tags with names that match this regex pattern are protected. Must be less than 100 characters. %{linkStart}What regex patterns are supported?%{linkEnd}',
            )
          "
        >
          <template #link="{ content }">
            <gl-link href="https://github.com/google/re2/wiki/syntax" target="_blank">{{
              content
            }}</gl-link>
          </template>
        </gl-sprintf>
      </template>
    </gl-form-group>

    <gl-form-group
      :label="s__('ContainerRegistry|Minimum role allowed to push')"
      label-for="input-minimum-access-level-for-push"
      :disabled="isFieldDisabled"
    >
      <gl-form-select
        id="input-minimum-access-level-for-push"
        v-model="protectionRuleFormData.minimumAccessLevelForPush"
        :options="$options.minimumAccessLevelOptions"
        :disabled="isFieldDisabled"
      />
      <template #description>
        {{
          s__(
            'ContainerRegistry|Only users with atleast this role can push tags with a name that matches the protection rule.',
          )
        }}
      </template>
    </gl-form-group>

    <gl-form-group
      :label="s__('ContainerRegistry|Minimum role allowed to delete')"
      label-for="input-minimum-access-level-for-delete"
      :disabled="isFieldDisabled"
    >
      <gl-form-select
        id="input-minimum-access-level-for-delete"
        v-model="protectionRuleFormData.minimumAccessLevelForDelete"
        :options="$options.minimumAccessLevelOptions"
        :disabled="isFieldDisabled"
      />
      <template #description>
        {{
          s__(
            'ContainerRegistry|Only users with atleast this role can delete tags with a name that matches the protection rule.',
          )
        }}
      </template>
    </gl-form-group>

    <div class="gl-flex gl-justify-start">
      <gl-button
        variant="confirm"
        type="submit"
        data-testid="add-rule-btn"
        :loading="showLoadingIcon"
        >{{ s__('ContainerRegistry|Add rule') }}</gl-button
      >
      <gl-button class="gl-ml-3" type="reset">{{ __('Cancel') }}</gl-button>
    </div>
  </gl-form>
</template>
