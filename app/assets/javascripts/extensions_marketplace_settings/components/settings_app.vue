<script>
import { uniqueId, mapValues } from 'lodash';
import {
  GlButton,
  GlAlert,
  GlCollapsibleListbox,
  GlForm,
  GlFormFields,
  GlFormCheckbox,
  GlSprintf,
} from '@gitlab/ui';
import { s__ } from '~/locale';
import toast from '~/vue_shared/plugins/global_toast';
import axios from '~/lib/utils/axios_utils';
import { logError } from '~/lib/logger';

const PRESET_CUSTOM = 'custom';
const PRESET_CUSTOM_LABEL = s__('ExtensionsMarketplace|Custom');

export default {
  components: {
    GlAlert,
    GlButton,
    GlCollapsibleListbox,
    GlForm,
    GlFormFields,
    GlFormCheckbox,
    GlSprintf,
  },
  props: {
    submitPath: {
      type: String,
      required: true,
    },
    presets: {
      type: Array,
      required: false,
      default: () => [],
    },
    initialValues: {
      type: Object,
      required: false,
      default: () => ({}),
    },
  },
  data() {
    const initialCustomValues = this.initialValues.custom_values || {};

    return {
      formId: uniqueId('extensions-marketplace-settings-form-'),
      baseFormFields: {
        enabled: { label: '' },
        preset: { label: s__('Settings|Preset') },
      },
      baseUrlFields: {
        serviceUrl: {
          label: s__('Settings|Service URL'),
          validators: [this.validateVscodeField(s__('Settings|Service URL is required.'))],
        },
        itemUrl: {
          label: s__('Settings|Item URL'),
          validators: [this.validateVscodeField(s__('Settings|Item URL is required.'))],
        },
        resourceUrlTemplate: {
          label: s__('Settings|Resource URL Template'),
          validators: [this.validateVscodeField(s__('Settings|Resource URL is required.'))],
        },
      },
      formValues: {
        enabled: this.initialValues.enabled || false,
        preset: this.initialValues.preset || PRESET_CUSTOM,
        // These are initialized in the watcher and change based on the preset
        serviceUrl: '',
        itemUrl: '',
        resourceUrlTemplate: '',
      },
      // Used to store off the "custom" preset values we want to persist when switching the "preset"
      customValues: {
        serviceUrl: initialCustomValues.service_url || '',
        itemUrl: initialCustomValues.item_url || '',
        resourceUrlTemplate: initialCustomValues.resource_url_template || '',
      },
      isLoading: false,
      errorMessage: '',
    };
  },
  computed: {
    isEnabled() {
      return this.formValues.enabled;
    },
    isCustomPreset() {
      return this.formValues.preset === PRESET_CUSTOM;
    },
    hasCustomValues() {
      return Array.from(Object.values(this.customValues)).every(Boolean);
    },
    vscodeFieldDescriptions() {
      return ['serviceUrl', 'itemUrl', 'resourceUrlTemplate'].map((x) => ({
        slotName: `group(${x})-label-description`,
        vscodeField: `extensionsGallery.${x}`,
      }));
    },
    formFields() {
      return mapValues(
        {
          ...this.baseFormFields,
          ...this.urlFields,
        },
        this.disableFieldIfNeeded,
      );
    },
    urlFields() {
      if (this.isCustomPreset) {
        return this.baseUrlFields;
      }

      return mapValues(this.baseUrlFields, ({ label }) => ({
        label,
        inputAttrs: {
          readonly: true,
        },
      }));
    },
    presetItems() {
      const items = this.presets.map(({ key, name }) => ({ value: key, text: name }));

      return [
        {
          value: PRESET_CUSTOM,
          text: PRESET_CUSTOM_LABEL,
        },
        ...items,
      ];
    },
    payload() {
      if (!this.formValues.enabled) {
        return {
          ...this.initialValues,
          enabled: false,
        };
      }

      if (this.formValues.preset === PRESET_CUSTOM) {
        return {
          enabled: true,
          preset: PRESET_CUSTOM,
          custom_values: {
            service_url: this.formValues.serviceUrl,
            item_url: this.formValues.itemUrl,
            resource_url_template: this.formValues.resourceUrlTemplate,
          },
        };
      }

      return {
        ...this.initialValues,
        enabled: true,
        preset: this.formValues.preset,
      };
    },
  },
  watch: {
    'formValues.preset': {
      immediate: true,
      handler(val, prevVal) {
        if (prevVal === PRESET_CUSTOM) {
          this.updateUrlValues(this.customValues, this.formValues);
        }

        const preset = this.presets.find(({ key }) => key === val);

        if (val === PRESET_CUSTOM && this.hasCustomValues) {
          this.updateUrlValues(this.formValues, this.customValues);
        } else if (preset) {
          this.updateUrlValues(this.formValues, preset.values);
        }
      },
    },
  },
  methods: {
    async onSubmit() {
      if (this.isLoading) {
        return;
      }

      this.isLoading = true;
      this.errorMessages = '';

      try {
        await axios.patch(this.submitPath, {
          application_setting: {
            vscode_extensions_marketplace: this.payload,
          },
        });
        toast(s__('ExtensionsMarketplace|Extensions marketplace settings updated.'));
      } catch (e) {
        // eslint-disable-next-line @gitlab/require-i18n-strings
        logError('Failed to update extensions marketplace settings. See error info:', e);
        this.errorMessage = s__(
          'ExtensionsMarketplace|Failed to update extensions marketplace settings. Please see the browser console for more information and try again.',
        );
      } finally {
        this.isLoading = false;
      }
    },
    disableFieldIfNeeded(field, key) {
      if (this.isEnabled || key === 'enabled') {
        return field;
      }

      return {
        ...field,
        inputAttrs: {
          disabled: true,
        },
      };
    },
    validateVscodeField(requiredFailMessage) {
      return (val) => {
        if (this.isEnabled && this.isCustomPreset && !val) {
          return requiredFailMessage;
        }

        return '';
      };
    },
    updateUrlValues(dest, source) {
      dest.serviceUrl = source.serviceUrl;
      dest.itemUrl = source.itemUrl;
      dest.resourceUrlTemplate = source.resourceUrlTemplate;
    },
  },
  I18N_SAVE: s__('Settings|Save changes'),
  I18N_VSCODE_FIELD_HELP: s__(
    'Settings|The %{field} used to configure VSCode extensinos marketplace.',
  ),
  VSCODE_FIELD_SERVICE_URL: 'extensionsGallery.serviceUrl',
  VSCODE_FIELD_ITEM_URL: 'extensionsGallery.itemUrl',
  VSCODE_FIELD_RESOURCE_URL_TEMPLATE: 'extensionsGallery.resourceUrlTemplate',
};
</script>
<template>
  <gl-form :id="formId" @submit.prevent>
    <gl-alert v-if="errorMessage" variant="danger" :dismissible="false">
      {{ errorMessage }}
    </gl-alert>
    <gl-form-fields v-model="formValues" :fields="formFields" :form-id="formId" @submit="onSubmit">
      <template #group(enabled)-label>
        <span></span>
      </template>
      <template #input(enabled)="{ id, value, input, blur }">
        <gl-form-checkbox :id="id" :checked="value" @input="input" @blur="blur">
          {{ s__('Settings|Enable extensions marketplace across the GitLab instance.') }}
        </gl-form-checkbox>
      </template>
      <template #input(preset)="{ id, value, input, blur }">
        <gl-collapsible-listbox
          :id="id"
          :selected="value"
          :items="presetItems"
          :disabled="!isEnabled"
          @select="input"
          @blur="blur"
        />
      </template>
      <template v-for="{ slotName, vscodeField } in vscodeFieldDescriptions" #[slotName]>
        <gl-sprintf :key="slotName" :message="$options.I18N_VSCODE_FIELD_HELP">
          <template #field>
            <code>{{ vscodeField }}</code>
          </template>
        </gl-sprintf>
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
        {{ $options.I18N_SAVE }}
      </gl-button>
    </div>
  </gl-form>
</template>
