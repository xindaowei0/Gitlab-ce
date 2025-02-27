<script>
import { GlCollapsibleListbox, GlFormInput } from '@gitlab/ui';

export default {
  name: 'ValueRenderer',
  components: {
    GlCollapsibleListbox,
    GlFormInput,
  },
  props: {
    item: {
      type: Object,
      required: true,
    },
  },
  computed: {
    inputValue: {
      get() {
        return this.item.value;
      },
      set(newValue) {
        this.$emit('update', {
          item: this.item,
          value: newValue,
        });
      },
    },
    dropdownOptions() {
      if (this.item.type === 'boolean') {
        return [
          { value: 'true', text: 'true' },
          { value: 'false', text: 'false' },
        ];
      }
      return (
        this.item.options.map((option) => ({
          value: option,
          text: option,
        })) || []
      );
    },
    inputType() {
      return this.item.type === 'number' ? 'number' : 'text';
    },
    isDropdown() {
      return this.item.type === 'boolean' || (this.item.type === 'array' && this.item.options);
    },
  },
};
</script>

<template>
  <div>
    <gl-collapsible-listbox
      v-if="isDropdown"
      v-model="inputValue"
      :items="dropdownOptions"
      :aria-label="item.name"
    />

    <gl-form-input v-else :value="inputValue" :type="inputType" @input="inputValue = $event" />
  </div>
</template>
