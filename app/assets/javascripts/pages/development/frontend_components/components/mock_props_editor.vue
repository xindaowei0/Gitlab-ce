<script>
import { GlForm, GlFormGroup, GlFormInput, GlButton } from '@gitlab/ui';

export default {
  components: {
    GlForm,
    GlFormGroup,
    GlFormInput,
    GlButton,
  },
  props: {
    props: {
      type: Object,
      required: true,
    },
    provide: {
      type: Object,
      required: false,
      default: () => ({}),
    },
  },
  data() {
    return {
      editableProps: {},
      editableProvide: {},
    };
  },
  watch: {
    props: {
      immediate: true,
      deep: true,
      handler(newProps) {
        this.editableProps = this.prepareEditableMockData(newProps);
      },
    },
    provide: {
      immediate: true,
      deep: true,
      handler(newProvide) {
        this.editableProvide = this.prepareEditableMockData(newProvide);
      },
    },
  },
  methods: {
    prepareEditableMockData(mockData) {
      return Object.entries(mockData || {}).reduce((acc, [key, value]) => {
        acc[key] =
          Array.isArray(value) || typeof value === 'object' || typeof value === 'boolean'
            ? JSON.stringify(value)
            : value;
        return acc;
      }, {});
    },
    handlePropsUpdate(key, value) {
      try {
        const parsedValue = JSON.parse(value);
        this.$emit('update:props', { ...this.props, [key]: parsedValue });
      } catch {
        this.$emit('update:props', { ...this.props, [key]: value });
      }
    },
    handleProvideUpdate(key, value) {
      try {
        const parsedValue = JSON.parse(value);
        this.editableProvide[key] = JSON.stringify(parsedValue);
      } catch {
        this.editableProvide[key] = value;
      }
    },
    reloadProvide() {
      const parsedProvide = Object.entries(this.editableProvide).reduce((acc, [key, value]) => {
        try {
          acc[key] = JSON.parse(value);
        } catch {
          acc[key] = value;
        }
        return acc;
      }, {});
      this.$emit('update:provide', parsedProvide);
      this.$emit('reload');
    },
  },
};
</script>

<template>
  <div class="gl-w-full gl-p-4">
    <div v-if="Object.keys(editableProps).length" class="gl-mb-6">
      <h4 class="gl-mb-4 gl-text-strong">{{ s__('Debug|Props') }}</h4>
      <gl-form>
        <gl-form-group
          v-for="(value, key) in editableProps"
          :key="key"
          :label="key"
          :label-for="`props-input-${key}`"
        >
          <gl-form-input
            :id="`props-input-${key}`"
            v-model="editableProps[key]"
            class="gl-rounded gl-border gl-w-full"
            @input="handlePropsUpdate(key, editableProps[key])"
          />
        </gl-form-group>
      </gl-form>
    </div>

    <div v-if="Object.keys(editableProvide).length">
      <h3 class="gl-mb-4 gl-text-strong">{{ s__('Debug|Provide') }}</h3>
      <gl-form>
        <gl-form-group
          v-for="(value, key) in editableProvide"
          :key="key"
          :label="key"
          :label-for="`provide-input-${key}`"
        >
          <gl-form-input
            :id="`provide-input-${key}`"
            v-model="editableProvide[key]"
            class="gl-rounded gl-border gl-w-full"
            @input="handleProvideUpdate(key, editableProvide[key])"
          />
        </gl-form-group>
      </gl-form>

      <gl-button variant="success" class="gl-mt-4" @click="reloadProvide">
        {{ s__('Debug|Reload Provide') }}
      </gl-button>
    </div>
  </div>
</template>
