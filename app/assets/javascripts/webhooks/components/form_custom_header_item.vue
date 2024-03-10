<script>
import { isEmpty } from 'lodash';
import { GlButton, GlFormGroup, GlFormInput } from '@gitlab/ui';
import { __, s__ } from '~/locale';
import { MASK_ITEM_VALUE_HIDDEN } from '../constants';

export default {
  components: {
    GlButton,
    GlFormGroup,
    GlFormInput,
  },
  props: {
    initialHeaderKey: {
      type: String,
      required: true,
    },
    initialHeaderValue: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      headerKey: this.initialHeaderKey,
      headerValue: this.initialHeaderValue,
    };
  },
  computed: {
    valueIsHidden() {
      return MASK_ITEM_VALUE_HIDDEN === this.headerValue;
    },
    keyInputId() {
      return `webhook-custom-header-key-${this.headerKey}`;
    },
    valueInputId() {
      return `webhook-custom-header-value-${this.headerKey}`;
    },
  },
  methods: {
    isEmpty,
  },
  i18n: {
    keyLabel: s__('Webhooks|Header name'),
    valueLabel: s__('Webhooks|Header value'),
    inputRequired: __('This field is required.'),
    removeButton: __('Remove'),
  },
};
</script>

<template>
  <div class="gl-display-flex gl-align-items-flex-start gl-gap-3 gl-mb-3">
    <gl-form-group
      :label="$options.i18n.keyLabel"
      :label-for="keyInputId"
      :invalid-feedback="$options.i18n.inputRequired"
      class="gl-flex-grow-1 gl-mb-0"
    >
      <gl-form-input
        :id="keyInputId"
        v-model="headerKey"
        name="hook[custom_headers][][key]"
        :readonly="valueIsHidden"
        :state="!isEmpty(headerKey)"
      />
    </gl-form-group>
    <gl-form-group
      :label="$options.i18n.valueLabel"
      :label-for="valueInputId"
      :invalid-feedback="$options.i18n.inputRequired"
      class="gl-flex-grow-1 gl-mb-0"
    >
      <gl-form-input
        :id="valueInputId"
        v-model="headerValue"
        name="hook[custom_headers][][value]"
        :state="!isEmpty(headerValue)"
      />
    </gl-form-group>
    <gl-button
      icon="remove"
      :aria-label="$options.i18n.removeButton"
      class="gl-mt-6"
      @click="$emit('remove', headerKey)"
    />
  </div>
</template>
