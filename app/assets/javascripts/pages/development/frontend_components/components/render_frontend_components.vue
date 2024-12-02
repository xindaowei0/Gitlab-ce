<script>
import {
  GlCollapsibleListbox,
  GlTooltip,
  GlForm,
  GlFormGroup,
  GlFormInput,
  GlLoadingIcon,
  GlButton,
} from '@gitlab/ui';
import { s__ } from '~/locale';
import mockProps from '../mock_props';
import ComponentRenderer from './component_renderer.vue';

export default {
  name: 'ComponentViewer',
  components: {
    GlCollapsibleListbox,
    GlTooltip,
    GlForm,
    GlFormGroup,
    GlFormInput,
    GlLoadingIcon,
    GlButton,
    ComponentRenderer,
  },
  data() {
    return {
      filePath: '',
      errorMessage: null,
      loading: false,
      searchResults: Object.keys(mockProps),
      props: {},
      displayProps: {},
      mockProvide: {},
      displayProvide: {}, // Editable version of mockProvide
      rendererKey: 0, // Used to force re-render of the ComponentRenderer
    };
  },
  computed: {
    propsForRendering() {
      return Object.entries(this.displayProps).reduce((acc, [key, value]) => {
        let parsedValue;
        try {
          if (typeof this.props[key] === 'number') {
            parsedValue = Number(value);
          } else if (typeof this.props[key] === 'boolean') {
            parsedValue = value === 'true';
          } else if (Array.isArray(this.props[key]) || typeof this.props[key] === 'object') {
            parsedValue = JSON.parse(value);
          } else {
            parsedValue = value;
          }
        } catch {
          parsedValue = value; // Fallback to string
        }
        acc[key] = parsedValue;
        return acc;
      }, {});
    },
  },
  watch: {
    filePath: {
      immediate: true,
      async handler(newFilePath) {
        this.loading = true;
        await this.syncMockProps(newFilePath);
        this.loading = false;
        this.updateURLState();
      },
    },
    displayProps: {
      deep: true,
      handler() {
        this.updateURLState();
      },
    },
    displayProvide: {
      deep: true,
      handler() {
        this.updateURLState();
      },
    },
  },
  created() {
    this.loadFromURL();
  },
  methods: {
    async syncMockProps(newFilePath) {
      if (!newFilePath) {
        this.props = {};
        this.displayProps = {};
        this.mockProvide = {};
        this.displayProvide = {};
        this.errorMessage = s__('Debug|Please select a file path.');
        return;
      }

      this.errorMessage = null;

      try {
        const mock = mockProps[newFilePath] || {};
        this.mockProvide = mock.provide || {};
        this.props = { ...mock.props };

        // Prepare editable versions of mockProvide and mockProps
        this.displayProvide = Object.entries(this.mockProvide || {}).reduce((acc, [key, value]) => {
          acc[key] =
            Array.isArray(value) || typeof value === 'object' || typeof value === 'boolean'
              ? JSON.stringify(value)
              : value;
          return acc;
        }, {});

        this.displayProps = Object.entries(mock.props || {}).reduce((acc, [key, value]) => {
          acc[key] =
            Array.isArray(value) || typeof value === 'object' || typeof value === 'boolean'
              ? JSON.stringify(value)
              : value;
          return acc;
        }, {});
      } catch (e) {
        this.errorMessage = s__('Debug|Failed to load props.');
      }
    },
    handleSearch(query) {
      this.searchResults = Object.keys(mockProps).filter((key) =>
        key.toLowerCase().includes(query.toLowerCase()),
      );
    },
    handleProvideUpdate(key, updateValue) {
      let tempValue;

      if (Array.isArray(this.mockProvide[key])) {
        tempValue = JSON.parse(updateValue);
        if (!Array.isArray(tempValue)) throw new Error();
      } else if (typeof this.mockProvide[key] === 'number') {
        tempValue = Number(updateValue);
      } else if (typeof this.mockProvide[key] === 'boolean') {
        tempValue = String(updateValue) === 'true';
      } else if (typeof this.mockProvide[key] === 'object') {
        tempValue = JSON.parse(updateValue);
        if (typeof tempValue !== 'object') throw new Error();
      } else {
        tempValue = updateValue;
      }

      this.mockProvide = { ...this.mockProvide, [key]: tempValue };
      this.displayProvide = { ...this.displayProvide, [key]: updateValue }; // Keep stringified version
    },
    handlePropUpdate(key, updateValue) {
      let tempValue;

      if (Array.isArray(this.props[key])) {
        tempValue = JSON.parse(updateValue);
        if (!Array.isArray(tempValue)) throw new Error();
      } else if (typeof this.props[key] === 'number') {
        tempValue = Number(updateValue);
      } else if (typeof this.props[key] === 'boolean') {
        tempValue = String(updateValue) === 'true';
      } else if (typeof this.props[key] === 'object') {
        tempValue = JSON.parse(updateValue);
        if (typeof tempValue !== 'object') throw new Error();
      } else {
        tempValue = updateValue;
      }

      this.props = { ...this.props, [key]: tempValue };
      this.displayProps = { ...this.displayProps, [key]: updateValue }; // Keep stringified version
    },
    reloadComponent() {
      this.rendererKey += 1; // Increment the key to force re-render
    },
    formatSearchResult(searchResults) {
      return searchResults.map((path) => ({ text: path, value: path }));
    },
    updateURLState() {
      const params = new URLSearchParams();

      // Add filePath
      if (this.filePath) params.set('filePath', this.filePath);

      // Add mockProps
      if (Object.keys(this.displayProps).length) {
        params.set('mockProps', JSON.stringify(this.displayProps));
      }

      // Add mockProvide
      if (Object.keys(this.displayProvide).length) {
        params.set('mockProvide', JSON.stringify(this.displayProvide));
      }

      // Update the URL
      const newURL = `${window.location.pathname}?${params.toString()}`;
      window.history.pushState({}, '', newURL);
    },
    loadFromURL() {
      const params = new URLSearchParams(window.location.search);

      // Load filePath
      if (params.has('filePath')) {
        this.filePath = params.get('filePath');
      }

      // Load mockProps
      if (params.has('mockProps')) {
        this.displayProps = JSON.parse(params.get('mockProps'));
      }

      // Load mockProvide
      if (params.has('mockProvide')) {
        this.displayProvide = JSON.parse(params.get('mockProvide'));
      }
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-h-screen gl-flex-col">
    <!-- File Path Selector -->
    <div class="gl-border-b gl-flex gl-flex-col gl-border-gray-300 gl-p-4">
      <label id="file-path-input-label" for="file-path-input" class="gl-mb-2 gl-font-bold">
        {{ s__('Debug|Component Path') }}
        <gl-tooltip target="file-path-input-label" class="gl-ml-2">
          {{ s__('Debug|Enter the full or partial file path of your component.') }}
        </gl-tooltip>
      </label>
      <gl-collapsible-listbox
        v-model="filePath"
        :items="formatSearchResult(searchResults)"
        :searchable="true"
        search-placeholder="Search for a file path..."
        header-text="Available Components"
        reset-button-label="Clear Selection"
        class="gl-mb-4 gl-w-full"
        start-opened
        fluid-width
        @search="handleSearch"
      />
    </div>

    <!-- Main Content -->
    <div v-if="filePath" class="gl-flex gl-flex-1">
      <!-- Component Renderer or Loading State -->
      <div class="gl-border-r gl-w-1/3 gl-border-gray-300 gl-p-4">
        <gl-loading-icon v-if="loading" size="lg" />
        <component-renderer
          v-else
          :key="rendererKey"
          :file-path="filePath"
          :mock-props="propsForRendering"
          :mock-provide="mockProvide"
        />
      </div>

      <!-- Props & Provide Editors -->
      <div class="gl-w-2/3 gl-p-4">
        <!-- Mock Props Editor -->
        <div class="gl-mb-6">
          <h3 class="gl-mb-4 gl-font-bold">{{ s__('Debug|Props & Internal State') }}</h3>
          <gl-form>
            <gl-form-group
              v-for="(value, key) in displayProps"
              :key="key"
              :label="key"
              :label-for="`input-${key}`"
            >
              <gl-form-input
                :id="`input-${key}`"
                v-model="displayProps[key]"
                class="gl-rounded gl-w-full gl-border-gray-300"
                @input="handlePropUpdate(key, displayProps[key])"
              />
            </gl-form-group>
          </gl-form>
        </div>

        <!-- Mock Provide Editor -->
        <div>
          <h3 class="gl-mb-4 gl-font-bold">{{ s__('Debug|Provide') }}</h3>
          <gl-form>
            <gl-form-group
              v-for="(value, key) in displayProvide"
              :key="key"
              :label="key"
              :label-for="`provide-input-${key}`"
            >
              <gl-form-input
                :id="`provide-input-${key}`"
                v-model="displayProvide[key]"
                class="gl-rounded gl-w-full gl-border-gray-300"
                @input="handleProvideUpdate(key, displayProvide[key])"
              />
            </gl-form-group>
          </gl-form>
          <gl-button variant="default" class="gl-mt-4" @click="reloadComponent">
            {{ s__('Debug|Click to reload component for changes to Provide to take effect') }}
          </gl-button>
        </div>
      </div>
    </div>
  </div>
</template>
