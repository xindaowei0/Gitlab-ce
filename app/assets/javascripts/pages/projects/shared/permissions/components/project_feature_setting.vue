<script>
import { GlIcon, GlToggle } from '@gitlab/ui';
import { featureAccessLevelNone } from '../constants';

export default {
  components: {
    GlIcon,
    GlToggle,
  },
  model: {
    prop: 'value',
    event: 'change',
  },
  props: {
    label: {
      type: String,
      required: false,
      default: '',
    },
    name: {
      type: String,
      required: false,
      default: '',
    },
    options: {
      type: Array,
      required: false,
      default: () => [],
    },
    value: {
      type: Number,
      required: false,
      default: 0,
    },
    preferredMaxValue: {
      type: Number,
      required: false,
      default: 0,
    },
    disabledInput: {
      type: Boolean,
      required: false,
      default: false,
    },
    disabledSelectInput: {
      type: Boolean,
      required: false,
      default: false,
    },
    showToggle: {
      type: Boolean,
      required: false,
      default: true,
    },
  },
  data() {
    return { initialValue: this.value };
  },
  computed: {
    internalValue: {
      get() {
        return this.value;
      },
      set(value) {
        this.$emit('change', value);
      },
    },

    featureEnabled() {
      return this.value !== 0;
    },

    displayOptions() {
      if (this.featureEnabled) {
        return this.options;
      }
      return [featureAccessLevelNone];
    },

    disableSelectInput() {
      return (
        this.disabledSelectInput ||
        this.disabledInput ||
        !this.featureEnabled ||
        this.displayOptions.length < 2
      );
    },
  },
  methods: {
    toggleFeature(featureEnabled) {
      const [firstOptionValue] = this.options[this.options.length - 1];

      const preferredEnabledValue = this.initialValue || this.preferredMaxValue;
      const isPreferredValueValid =
        preferredEnabledValue !== 0 &&
        Boolean(this.options.find(([value]) => value === preferredEnabledValue));

      const enabledValue = isPreferredValueValid ? preferredEnabledValue : firstOptionValue;

      this.$emit('change', featureEnabled ? enabledValue : 0);
    },
  },
};
</script>

<template>
  <div :data-for="name" class="project-feature-controls gl-mx-0 gl-mt-2 gl-flex">
    <input v-if="name" :name="name" :value="value" type="hidden" />
    <gl-toggle
      v-if="showToggle"
      class="gl-mr-3"
      :value="featureEnabled"
      :disabled="disabledInput"
      :label="label"
      label-position="hidden"
      @change="toggleFeature"
    />
    <div class="select-wrapper gl-grow">
      <select
        v-model="internalValue"
        :disabled="disableSelectInput"
        class="form-control project-repo-select select-control"
      >
        <option
          v-for="[optionValue, optionName] in displayOptions"
          :key="optionValue"
          :value="optionValue"
        >
          {{ optionName }}
        </option>
      </select>
      <gl-icon name="chevron-down" class="gl-absolute gl-right-3 gl-top-3" variant="default" />
    </div>
  </div>
</template>
