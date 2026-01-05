<script>
import { GlAlert } from '@gitlab/ui';
import { s__ } from '~/locale';
import InputCopyToggleVisibility from '~/vue_shared/components/input_copy_toggle_visibility/input_copy_toggle_visibility.vue';

export default {
  name: 'CreatedPersonalAccessToken',
  components: {
    GlAlert,
    InputCopyToggleVisibility,
  },
  props: {
    value: {
      type: String,
      required: false,
      default: null,
    },
  },
  emits: ['input'],
  computed: {
    formInputGroupProps() {
      return {
        'data-testid': this.$options.inputId,
        autocomplete: 'off', // Avoids the revealed token to be added to the search field
      };
    },
  },
  methods: {
    handleDismiss() {
      this.$emit('input', null);
    },
  },
  i18n: {
    copy: s__('AccessTokens|Copy personal access token'),
    label: s__('AccessTokens|Your personal access token'),
    description: s__("AccessTokens|Make sure you save it - you won't be able to access it again."),
  },
  inputId: 'created-access-token-field',
};
</script>

<template>
  <gl-alert v-if="value" variant="success" class="gl-mb-5" @dismiss="handleDismiss">
    <input-copy-toggle-visibility
      :copy-button-title="$options.i18n.copy"
      :label="$options.i18n.label"
      :label-for="$options.inputId"
      :value="value"
      :form-input-group-props="formInputGroupProps"
      readonly
      size="xl"
      class="gl-mb-0"
    >
      <template #description>
        {{ $options.i18n.description }}
      </template>
    </input-copy-toggle-visibility>
  </gl-alert>
</template>
