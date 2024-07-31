<script>
import { GlButton, GlForm, GlFormGroup, GlFormInput } from '@gitlab/ui';
import { isValidURL } from '~/lib/utils/url_utility';
import { I18N, NAME_TAKEN_SERVER_ERROR, URL_TAKEN_SERVER_ERROR } from '../constants';

export default {
  name: 'StatusCheckForm',
  I18N,
  components: {
    GlButton,
    GlForm,
    GlFormGroup,
    GlFormInput,
  },
  props: {
    selectedStatusCheck: {
      type: Object,
      required: false,
      default: () => null,
    },
    isLoading: {
      type: Boolean,
      required: false,
      default: false,
    },
    serverValidationErrors: {
      type: Array,
      required: false,
      default: () => [],
    },
  },
  data() {
    const { name = '', externalUrl = '' } = this.selectedStatusCheck || {};
    return {
      name,
      externalUrl,
      showValidation: false,
    };
  },
  computed: {
    isValid() {
      return this.isValidName && this.isValidURL;
    },
    isValidName() {
      return Boolean(this.name);
    },
    isValidURL() {
      return Boolean(this.externalUrl) && isValidURL(this.externalUrl);
    },
    nameState() {
      return (
        !this.showValidation ||
        (this.isValidName && !this.serverValidationErrors.includes(NAME_TAKEN_SERVER_ERROR))
      );
    },
    urlState() {
      return (
        !this.showValidation ||
        (this.isValidURL && !this.serverValidationErrors.includes(URL_TAKEN_SERVER_ERROR))
      );
    },
    invalidNameMessage() {
      if (this.serverValidationErrors.includes(NAME_TAKEN_SERVER_ERROR)) {
        return this.$options.I18N.statusCheckForm.nameTaken;
      }

      return this.$options.I18N.statusCheckForm.nameMissing;
    },
    invalidUrlMessage() {
      if (this.serverValidationErrors.includes(URL_TAKEN_SERVER_ERROR)) {
        return this.$options.I18N.statusCheckForm.urlTaken;
      }

      return this.$options.I18N.statusCheckForm.invalidUrl;
    },
  },
  methods: {
    saveChanges() {
      this.showValidation = true;

      if (this.isValid) {
        const { name, externalUrl } = this;
        this.$emit('save', { name, externalUrl });
      }
    },
  },
  serviceNameInput: 'service-name-input',
  apiUrlInput: 'api-url-input',
};
</script>

<template>
  <gl-form novalidate>
    <gl-form-group
      :label="$options.I18N.statusCheckForm.serviceNameLabel"
      :label-for="$options.serviceNameInput"
      :description="$options.I18N.statusCheckForm.serviceNameDescription"
      :state="nameState"
      :invalid-feedback="invalidNameMessage"
      class="gl-border-none"
    >
      <gl-form-input :id="$options.serviceNameInput" v-model="name" />
    </gl-form-group>

    <gl-form-group
      :label="$options.I18N.statusCheckForm.apiLabel"
      :label-for="$options.apiUrlInput"
      :description="$options.I18N.statusCheckForm.apiDescription"
      :state="urlState"
      :invalid-feedback="invalidUrlMessage"
      class="gl-border-none"
    >
      <!-- eslint-disable @gitlab/vue-require-i18n-attribute-strings -->
      <gl-form-input
        :id="$options.apiUrlInput"
        v-model="externalUrl"
        type="url"
        data-testid="api-url-input"
        placeholder="https://api.gitlab.com"
      />
    </gl-form-group>

    <div>
      <gl-button
        variant="confirm"
        data-testid="save-btn"
        :loading="isLoading"
        @click="saveChanges()"
      >
        {{ $options.I18N.saveChanges }}
      </gl-button>
      <gl-button
        variant="confirm"
        data-testid="cancel-btn"
        category="secondary"
        type="submit"
        @click="$emit('close')"
      >
        {{ $options.I18N.cancel }}
      </gl-button>
    </div>
  </gl-form>
</template>
