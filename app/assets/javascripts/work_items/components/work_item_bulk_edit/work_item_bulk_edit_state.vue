<script>
import { GlCollapsibleListbox, GlFormGroup } from '@gitlab/ui';
import { __ } from '~/locale';

export default {
  listboxItems: [
    { text: __('Open'), value: 'reopen' },
    { text: __('Closed'), value: 'close' },
  ],
  components: {
    GlCollapsibleListbox,
    GlFormGroup,
  },
  data() {
    return {
      state: undefined,
    };
  },
  computed: {
    toggleText() {
      const selected = this.$options.listboxItems.find((option) => option.value === this.state);
      return selected?.text || __('Select state');
    },
  },
  methods: {
    reset() {
      this.state = undefined;
      this.$emit('select', undefined);
      this.$refs.listbox.close();
    },
  },
};
</script>

<template>
  <gl-form-group :label="__('State')">
    <gl-collapsible-listbox
      ref="listbox"
      v-model="state"
      block
      :header-text="__('Select state')"
      is-check-centered
      :items="$options.listboxItems"
      :reset-button-label="__('Reset')"
      :toggle-text="toggleText"
      @reset="reset"
      @select="$emit('select', $event)"
    />
  </gl-form-group>
</template>
