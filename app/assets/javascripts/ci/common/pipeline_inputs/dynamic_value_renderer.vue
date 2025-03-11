<script>
import { GlCollapsibleListbox, GlFormInput, GlTooltipDirective } from '@gitlab/ui';
import { __ } from '~/locale';
import validation, { initForm } from '~/vue_shared/directives/validation';

/**
 * DynamicValueRenderer
 *
 * This component dynamically renders the appropriate input field based on the data type.
 * It supports multiple input types:
 * - Boolean: Rendered as a dropdown with true/false options
 * - Array: Rendered as a text input field unless options are included
 * - Number: Rendered as a number input field unless options are included
 * - String/Others: Rendered as a text input field unless options are included
 *
 * The component emits update events when values change, allowing parent components
 * to track and manage the state of these inputs.
 */

const INPUT_TYPES = {
  ARRAY: 'ARRAY',
  BOOLEAN: 'BOOLEAN',
  NUMBER: 'NUMBER',
  STRING: 'STRING',
};

const feedbackMap = {
  valueMissing: {
    isInvalid: (el) => el.validity?.valueMissing,
    message: __('This is mandatory and must be defined.'),
  },
  numberTypeMismatch: {
    isInvalid: (el) => {
      return (
        el.dataset.fieldType === INPUT_TYPES.NUMBER &&
        el.value &&
        !Number.isFinite(Number(el.value))
      );
    },
    message: __('The value cannot contain any non-numeric characters.'),
  },
  regexMismatch: {
    isInvalid: (el) => el.validity?.patternMismatch,
    message: __('The value must match the required regex pattern.'),
  },
};

export default {
  name: 'DynamicValueRenderer',
  components: {
    GlCollapsibleListbox,
    GlFormInput,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
    validation: validation(feedbackMap),
  },
  props: {
    item: {
      type: Object,
      required: true,
    },
  },
  emits: ['update'],
  data() {
    return {
      form: initForm({
        fields: {
          [this.item.name]: {
            value: this.item.default,
            required: this.item.required || false,
          },
        },
        showValidation: false,
      }),
    };
  },
  computed: {
    inputValue: {
      get() {
        // Convert boolean values to strings for the dropdown
        if (this.item.type === INPUT_TYPES.BOOLEAN) {
          return this.item.default?.toString() || 'false';
        }

        // For arrays, convert to JSON string
        if (this.item.type === INPUT_TYPES.ARRAY && Array.isArray(this.item.default)) {
          return JSON.stringify(this.item.default);
        }

        return this.item.default;
      },
      set(newValue) {
        // For boolean, convert string back to boolean
        if (this.item.type === INPUT_TYPES.BOOLEAN) {
          this.emitUpdate(newValue === 'true');
          return;
        }

        // For arrays, try JSON parse first, then comma-split as fallback
        if (this.item.type === INPUT_TYPES.ARRAY && typeof newValue === 'string') {
          try {
            // Try JSON parse for complex arrays
            const parsed = JSON.parse(newValue);
            this.emitUpdate(Array.isArray(parsed) ? parsed : [parsed]);
          } catch {
            // Fallback to comma-split for simple input
            this.emitUpdate(newValue.split(',').map((item) => item.trim()));
          }
        } else {
          this.emitUpdate(newValue);
        }
      },
    },
    dropdownOptions() {
      if (this.item.type === INPUT_TYPES.BOOLEAN) {
        return [
          { value: 'true', text: 'true' },
          { value: 'false', text: 'false' },
        ];
      }
      return this.item.options?.map((option) => ({ value: option, text: option })) || [];
    },
    headerText() {
      return this.item.type === INPUT_TYPES.BOOLEAN ? __('Value') : __('Options');
    },
    invalidTooltipTitle() {
      const field = this.form.fields[this.item.name];

      if (this.item.regex && field?.feedback === feedbackMap.regexMismatch.message) {
        return `${__('Pattern')}: ${this.item.regex}`;
      }

      return '';
    },
    isDropdown() {
      return this.item.type === INPUT_TYPES.BOOLEAN || Boolean(this.item.options?.length);
    },
  },
  methods: {
    emitUpdate(value) {
      this.$emit('update', {
        item: this.item,
        value,
      });
    },
  },
};
</script>

<template>
  <div>
    <gl-collapsible-listbox
      v-if="isDropdown"
      v-model="inputValue"
      block
      :aria-label="item.name"
      :header-text="headerText"
      :items="dropdownOptions"
    />
    <div v-else>
      <gl-form-input
        v-model="inputValue"
        v-validation:[form.showValidation]
        :aria-label="item.name"
        :data-field-type="item.type"
        :name="item.name"
        :pattern="item.regex"
        :required="item.required"
        :state="form.fields[item.name]?.state"
      />
      <div
        v-if="form.fields[item.name]?.feedback"
        v-gl-tooltip
        :title="invalidTooltipTitle"
        class="gl-mt-4 gl-text-danger"
      >
        {{ form.fields[item.name].feedback }}
      </div>
    </div>
  </div>
</template>
