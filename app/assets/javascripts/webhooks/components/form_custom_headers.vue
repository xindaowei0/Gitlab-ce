<script>
import { GlLink, GlFormGroup, GlFormRadio, GlFormRadioGroup } from '@gitlab/ui';
import { s__ } from '~/locale';
import FormCustomHeaderItem from './form_custom_header_item.vue';

const MAXIMUM_CUSTOM_HEADERS = 20;

export default {
  components: {
    FormCustomHeaderItem,
    GlLink,
    GlFormGroup,
    GlFormRadio,
    GlFormRadioGroup,
  },
  props: {
    initialCustomHeaders: {
      type: Array,
      required: true,
    },
  },
  data() {
    return {
      customHeaders: this.initialCustomHeaders,
      customHeadersEnabled: this.initialCustomHeaders.length > 0,
    };
  },
  computed: {
    maximumCustomHeadersReached() {
      return this.customHeaders.length >= MAXIMUM_CUSTOM_HEADERS;
    },
  },
  watch: {
    customHeadersEnabled(newValue) {
      if (newValue && this.customHeaders.length === 0) {
        this.addItem();
      }
    },
  },
  methods: {
    addItem() {
      this.customHeaders.push({ key: '', value: '' });
    },
    removeItem(key) {
      this.customHeaders.splice(
        this.customHeaders.findIndex((header) => header.key === key),
        1,
      );
    },
  },
  i18n: {
    addItem: s__('Webhooks|+ Add another custom header'),
    noCustomHeaders: s__('Webhooks|No custom headers'),
    withCustomHeaders: s__('Webhooks|With custom headers'),
    customHeaders: s__('Webhooks|Custom Headers'),
  },
};
</script>

<template>
  <gl-form-group :label="$options.i18n.customHeaders">
    <gl-form-radio-group v-model="customHeadersEnabled">
      <gl-form-radio :value="false">{{ $options.i18n.noCustomHeaders }}</gl-form-radio>
      <gl-form-radio :value="true">{{ $options.i18n.withCustomHeaders }}</gl-form-radio>
    </gl-form-radio-group>

    <template v-if="customHeadersEnabled">
      <form-custom-header-item
        v-for="{ value, key } in customHeaders"
        :key="`custom-header-${key}`"
        :initial-header-key="key"
        :initial-header-value="value"
        @remove="removeItem"
      />
      <div class="gl-mb-5">
        <gl-link v-if="!maximumCustomHeadersReached" @click="addItem">
          {{ $options.i18n.addItem }}
        </gl-link>
      </div>
    </template>
  </gl-form-group>
</template>
