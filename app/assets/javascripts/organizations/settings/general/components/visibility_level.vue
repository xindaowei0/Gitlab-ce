<script>
import { GlForm, GlFormFields, GlButton } from '@gitlab/ui';
import { s__, __ } from '~/locale';
import { createAlert, VARIANT_INFO } from '~/alert';
import SettingsBlock from '~/vue_shared/components/settings/settings_block.vue';
import VisibilityLevelRadioButtons from '~/visibility_level/components/visibility_level_radio_buttons.vue';
import {
  ORGANIZATION_VISIBILITY_LEVEL_DESCRIPTIONS,
  VISIBILITY_LEVELS_INTEGER_TO_STRING,
} from '~/visibility_level/constants';
import { restrictedVisibilityLevelsMessage } from '~/visibility_level/utils';
import { FORM_FIELD_VISIBILITY_LEVEL } from '~/organizations/shared/constants';
import HelpPageLink from '~/vue_shared/components/help_page_link/help_page_link.vue';
import { convertToGraphQLId } from '~/graphql_shared/utils';
import { TYPE_ORGANIZATION } from '~/graphql_shared/constants';
import FormErrorsAlert from '~/vue_shared/components/form/errors_alert.vue';
import organizationUpdateMutation from '../graphql/mutations/organization_update.mutation.graphql';

export default {
  name: 'VisibilityLevel',
  components: {
    GlForm,
    GlFormFields,
    GlButton,
    HelpPageLink,
    SettingsBlock,
    VisibilityLevelRadioButtons,
    FormErrorsAlert,
  },
  inject: ['organization', 'availableVisibilityLevels', 'restrictedVisibilityLevels'],
  formId: 'organization-visibility-form',
  i18n: {
    submitButtonText: __('Save changes'),
    settingsBlock: {
      title: __('Visibility'),
      description: s__('Organization|Choose organization visibility level.'),
    },
    learnMore: __('Learn more'),
    errorMessage: s__(
      'Organization|An error occurred updating your organization. Please try again.',
    ),
    successMessage: s__('Organization|Organization visibility level was successfully updated.'),
  },
  ORGANIZATION_VISIBILITY_LEVEL_DESCRIPTIONS,
  data() {
    return {
      formValues: {
        [FORM_FIELD_VISIBILITY_LEVEL]: this.organization.visibilityLevel,
      },
      loading: false,
      errors: [],
    };
  },
  computed: {
    fields() {
      return {
        [FORM_FIELD_VISIBILITY_LEVEL]: {
          label: __('Visibility level'),
          labelDescription: __('Who can see this organization?'),
          groupAttrs: {
            description: restrictedVisibilityLevelsMessage({
              availableVisibilityLevels: this.availableVisibilityLevels,
              restrictedVisibilityLevels: this.restrictedVisibilityLevels,
            }),
          },
        },
      };
    },
  },
  methods: {
    async onSubmit() {
      this.errors = [];
      this.loading = true;

      try {
        const {
          data: {
            organizationUpdate: { errors },
          },
        } = await this.$apollo.mutate({
          mutation: organizationUpdateMutation,
          variables: {
            input: {
              id: convertToGraphQLId(TYPE_ORGANIZATION, this.organization.id),
              visibility:
                VISIBILITY_LEVELS_INTEGER_TO_STRING[this.formValues[FORM_FIELD_VISIBILITY_LEVEL]],
            },
          },
        });

        if (errors.length) {
          this.errors = errors;

          return;
        }

        createAlert({ message: this.$options.i18n.successMessage, variant: VARIANT_INFO });
      } catch (error) {
        createAlert({ message: this.$options.i18n.errorMessage, error, captureError: true });
      } finally {
        this.loading = false;
      }
    },
  },
};
</script>

<template>
  <settings-block id="organization-settings-visibility">
    <template #title>{{ $options.i18n.settingsBlock.title }}</template>
    <template #description>{{ $options.i18n.settingsBlock.description }}</template>
    <template #default>
      <form-errors-alert v-model="errors" :scroll-on-error="true" />
      <gl-form :id="$options.formId">
        <gl-form-fields
          v-model="formValues"
          :form-id="$options.formId"
          :fields="fields"
          @submit="onSubmit"
        >
          <template #group(visibilityLevel)-label-description>
            {{ fields.visibilityLevel.labelDescription }}
            <help-page-link href="user/public_access">{{ $options.i18n.learnMore }}</help-page-link
            >.
          </template>
          <template #input(visibilityLevel)="{ value, input }">
            <visibility-level-radio-buttons
              :checked="value"
              :visibility-levels="availableVisibilityLevels"
              :visibility-level-descriptions="$options.ORGANIZATION_VISIBILITY_LEVEL_DESCRIPTIONS"
              @input="input"
            />
          </template>
        </gl-form-fields>
        <gl-button
          type="submit"
          variant="confirm"
          :loading="loading"
          class="js-no-auto-disable"
          data-testid="submit-button"
          >{{ $options.i18n.submitButtonText }}</gl-button
        >
      </gl-form>
    </template>
  </settings-block>
</template>
