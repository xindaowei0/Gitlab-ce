<script>
import { GlFormInput, GlFormGroup } from '@gitlab/ui';
import { __ } from '~/locale';

export default {
  name: 'GoogleCloudField',
  components: {
    GlFormInput,
    GlFormGroup,
  },
  model: {
    prop: 'value',
    event: 'change',
  },
  props: {
    value: {
      type: Object,
      required: false,
      default: () => ({ value: '', state: true }),
      validator: ({ value, state }) => typeof value === 'string' && typeof state === 'boolean',
    },
    invalidFeedbackIfEmpty: {
      type: String,
      required: false,
      default: __('This field is required.'),
    },
    invalidFeedbackIfMalformed: {
      type: String,
      required: false,
      default: __('This value is not valid.'),
    },
    regexp: {
      type: RegExp,
      required: false,
      default: null,
    },
    name: {
      type: String,
      required: true,
    },
    label: {
      type: String,
      required: false,
      default: '',
    },
  },
  data() {
    return {
      state: false,
      invalidFeedback: '',
    };
  },
  methods: {
    onChange(value) {
      if (!value) {
        this.state = false;
        this.invalidFeedback = this.invalidFeedbackIfEmpty;
      } else if (this.regexp && !value.match(this.regexp)) {
        this.state = false;
        this.invalidFeedback = this.invalidFeedbackIfMalformed;
      } else {
        this.state = true;
        this.invalidFeedback = '';
      }
      this.$emit('change', { state: this.state, value });
    },
  },
};
</script>
<template>
  <gl-form-group
    :label-for="name"
    :state="state"
    :invalid-feedback="invalidFeedback"
    :label="label"
  >
    <template v-for="slot in Object.keys($scopedSlots)">
      <slot :name="slot"></slot>
    </template>
    <gl-form-input
      :id="name"
      :name="name"
      :value="value ? value.value : ''"
      :class="{ 'is-invalid': Boolean(invalidFeedback) }"
      type="text"
      @change="onChange"
    />
  </gl-form-group>
</template>
