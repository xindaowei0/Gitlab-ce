<script>
import { s__ } from '~/locale';
import componentMapping from '../mapping/component_mapping';

export default {
  provide() {
    return this.mockProvide;
  },
  props: {
    filePath: {
      type: String,
      required: true,
    },
    mockProps: {
      type: Object,
      required: true,
    },
    mockProvide: {
      type: Object,
      required: false,
      default: () => ({}),
    },
  },

  data() {
    return {
      component: null,
    };
  },

  async created() {
    try {
      const componentName = this.getComponentNameFromFilePath(this.filePath);
      if (componentMapping[componentName]) {
        const componentModule = await componentMapping[componentName]();
        this.component = componentModule.default || componentModule;
      } else {
        this.$emit('error', s__('Debug|Component not found.'));
      }
    } catch (error) {
      this.$emit('error', `${s__('Debug|Failed to load component:')} ${this.filePath}`);
    }
  },

  methods: {
    getComponentNameFromFilePath(filePath) {
      return filePath.replace(/\.vue$/, '').replace(/\//g, '__');
    },
  },
};
</script>

<template>
  <component :is="component" v-if="component" v-bind="mockProps" />
</template>
