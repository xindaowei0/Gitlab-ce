<script>
import { uniqueId } from 'lodash';
import { GlAlert, GlButton, GlForm, GlFormFields, GlFormTextarea } from '@gitlab/ui';
import { __ } from '~/locale';

export default {
  components: {
    GlAlert,
    GlButton,
    GlForm,
    GlFormFields,
    GlFormTextarea,
  },
  props: {
    submitPath: {
      type: String,
      required: true,
    },
    initialSettings: {
      type: Object,
      required: false,
      default: () => ({}),
    },
  },
  data() {
    return {
      formId: uniqueId('extensions-marketplace-settings-form-'),
      formValues: {
        settings: JSON.stringify(this.initialSettings, null, 2),
      },
      isLoading: false,
    };
  },
  FIELDS: {
    settings: {
      label: __('Settings'),
    },
  },
};
</script>
<template>
  <div>
    <gl-form :id="formId" @submit.prevent>
      <gl-alert v-if="errorMessage" variant="danger" :dismissible="false">
        {{ errorMessage }}
      </gl-alert>
      <gl-form-fields
        v-model="formValues"
        :fields="$options.FIELDS"
        :form-id="formId"
        @submit="onSubmit"
      >
        <template #input(settings)="{ id, value, input, blur }">
          <gl-form-textarea :id="id" :value="value" @input="input" @blur="blur" />
        </template>
      </gl-form-fields>
      <div class="gl-flex">
        <gl-button
          class="js-no-auto-disable"
          type="submit"
          variant="confirm"
          category="primary"
          :loading="isLoading"
        >
          {{ __('Save') }}
        </gl-button>
      </div>
    </gl-form>

    <pre>{{ JSON.stringify(initialValues, null, 2) }}</pre>
  </div>
</template>
