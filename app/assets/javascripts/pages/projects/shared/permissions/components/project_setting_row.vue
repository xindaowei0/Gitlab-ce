<script>
import { GlFormCheckbox, GlIcon, GlToggle } from '@gitlab/ui';
import { featureAccessLevelNone } from '../constants';

export default {
  components: {
    GlFormCheckbox,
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
    disabledInput: {
      type: Boolean,
      required: false,
      default: false,
    },
    showToggle: {
      type: Boolean,
      required: false,
      default: true,
    },
    label: {
      type: String,
      required: false,
      default: null,
    },
    helpPath: {
      type: String,
      required: false,
      default: null,
    },
    helpText: {
      type: String,
      required: false,
      default: null,
    },
    locked: {
      type: Boolean,
      required: false,
      default: false,
    },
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

    displaySelectInput() {
      return this.disabledInput || !this.featureEnabled || this.displayOptions.length < 2;
    },
  },
  methods: {
    toggleFeature(featureEnabled) {
      if (featureEnabled === false || this.options.length < 1) {
        this.$emit('change', 0);
      } else {
        const [firstOptionValue] = this.options[this.options.length - 1];
        this.$emit('change', firstOptionValue);
      }
    },
  },
};
</script>

<template>
  <div class="project-feature-row">
    <div :data-for="name" class="gl-mx-0 gl-mt-2">
      <div class="gl-mb-2 gl-flex">
        <input v-if="name" :name="name" :value="value" type="hidden" />
        <gl-form-checkbox
          :disabled="disabledInput"
          :checked="featureEnabled"
          @change="toggleFeature"
        >
          <label v-if="label" class="!gl-mb-0" :class="{ 'gl-text-disabled': locked }">
            {{ label }}
          </label>
          <slot name="label-icon"></slot>
          <template v-if="helpText" #help>
            <div>
              <span class="gl-text-subtle"> {{ helpText }} </span>
              <span v-if="helpPath"
                ><a :href="helpPath" target="_blank">{{ __('Learn more') }}</a
                >.</span
              >
            </div>
          </template>
        </gl-form-checkbox>
      </div>

      <div class="select-wrapper project-feature-controls gl-ml-6">
        <select
          v-model="internalValue"
          :disabled="displaySelectInput"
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
        <gl-icon name="chevron-down" class="gl-absolute gl-right-3 gl-top-3 gl-text-gray-500" />
      </div>
    </div>
  </div>
</template>
