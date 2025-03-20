<script>
import { GlCollapsibleListbox, GlTooltip, GlLoadingIcon, GlAlert, GlCollapse } from '@gitlab/ui';
import { s__ } from '~/locale';
import componentTestData from '../data/component_test_data.json';
import styleData from '../data/style_data.json';
import ComponentRenderer from './component_renderer.vue';
import MockPropsEditor from './mock_props_editor.vue';

export default {
  components: {
    GlCollapsibleListbox,
    GlTooltip,
    GlLoadingIcon,
    GlAlert,
    GlCollapse,
    ComponentRenderer,
    MockPropsEditor,
  },
  data() {
    return {
      filePath: '',
      selectedUrl: '',
      errorMessage: null,
      loading: false,
      searchResults: Object.keys(componentTestData),
      props: {},
      mockProvide: {},
      rendererKey: 0,
      urlsForComponent: [],
      selectedStyles: [],
      inlineStyles: [],
      componentMockDataOptions: [],
      mockPropsOpen: false,
      stylesOpen: false,
    };
  },
  computed: {
    propsForRendering() {
      return this.props;
    },
    listboxItems() {
      return this.searchResults.map((path) => ({ text: path, value: path }));
    },
    urlListboxItems() {
      return this.urlsForComponent.map((url, index) => ({
        text: url,
        value: url,
        key: `${url}-${index}`,
      }));
    },
  },
  watch: {
    filePath: {
      immediate: true,
      async handler(newFilePath) {
        this.loading = true;
        await this.syncMockData(newFilePath);
        this.loading = false;
        this.updateURLState();
      },
    },
    selectedUrl: {
      immediate: true,
      handler(newUrl) {
        this.updatePropsAndProvideForUrl(newUrl);
      },
    },
  },
  created() {
    this.loadFromURL();
  },
  methods: {
    async syncMockData(newFilePath) {
      if (!newFilePath) {
        this.resetMockData();
        this.errorMessage = s__('FE-Test|Please select a file path.');
        return;
      }

      this.errorMessage = null;

      try {
        const componentMockDataOptions = componentTestData[newFilePath];
        if (!componentMockDataOptions) {
          this.resetMockData();
          this.errorMessage = s__('FE-Test|Component data not found.');
          return;
        }

        this.componentMockDataOptions = componentMockDataOptions;

        this.urlsForComponent = componentMockDataOptions.flatMap(
          (entry) => entry.urlsWithThisData || [],
        );
        this.urlsForComponent = [...new Set(this.urlsForComponent)];

        this.selectedUrl = this.urlsForComponent[0] || '';

        if (!this.selectedUrl) {
          this.resetMockData();
          this.errorMessage = s__('FE-Test|No URLs available for the selected component.');
          return;
        }

        // Now that the first URL is selected, update props/provide/styles
        this.updatePropsAndProvideForUrl(this.selectedUrl);
      } catch (error) {
        this.errorMessage = s__('FE-Test|Failed to load mock data.');
      }
    },
    updatePropsAndProvideForUrl(url) {
      if (!url || !this.componentMockDataOptions.length) {
        return;
      }

      const mockData = this.componentMockDataOptions.find((entry) =>
        entry.urlsWithThisData?.includes(url),
      );

      if (mockData) {
        this.mockProvide = mockData.provide || {};
        this.props = { ...mockData.props };
        this.syncStyles(url);
        this.reloadComponent();
      } else {
        this.resetMockData();
        this.errorMessage = s__('FE-Test|No matching data found for the selected URL.');
      }
    },
    syncStyles(url) {
      const styles = styleData[url] || { stylesheets: [], inlineStyles: [] };
      this.selectedStyles = styles.stylesheets;
      this.inlineStyles = styles.inlineStyles;
      this.injectStyles();
    },
    resetMockData() {
      this.props = {};
      this.mockProvide = {};
      this.urlsForComponent = [];
      this.selectedStyles = [];
      this.inlineStyles = [];
      this.componentMockDataOptions = [];
    },
    injectStyles() {
      document.querySelectorAll('[data-injected-style]').forEach((node) => node.remove());

      this.selectedStyles.forEach((stylesheet) => {
        const link = document.createElement('link');
        link.rel = 'stylesheet';
        link.href = stylesheet.href;
        link.type = stylesheet.type || 'text/css';
        link.media = stylesheet.media || 'all';
        link.dataset.injectedStyle = 'true';
        document.head.appendChild(link);
      });

      this.inlineStyles.forEach((style) => {
        const styleNode = document.createElement('style');
        styleNode.type = style.type || 'text/css';
        styleNode.textContent = style.content;
        styleNode.dataset.injectedStyle = 'true';
        document.head.appendChild(styleNode);
      });
    },
    handleSearch(query) {
      this.searchResults = Object.keys(componentTestData).filter((key) =>
        key.toLowerCase().includes(query.toLowerCase()),
      );
    },
    reloadComponent() {
      this.rendererKey += 1;
    },
    updateURLState() {
      const params = new URLSearchParams();

      if (this.filePath) params.set('filePath', this.filePath);
      if (this.selectedUrl) params.set('url', this.selectedUrl);

      const newURL = `${window.location.pathname}?${params.toString()}`;
      window.history.pushState({}, '', newURL);
    },
    loadFromURL() {
      const params = new URLSearchParams(window.location.search);

      if (params.has('filePath')) {
        this.filePath = params.get('filePath');
      }

      if (params.has('url')) {
        this.selectedUrl = params.get('url');
      }
    },
    handleRendererError(message) {
      this.errorMessage = message;
    },
    handlePropsUpdate(updatedProps) {
      this.props = { ...updatedProps };
      this.reloadComponent();
    },
    handleProvideUpdate(updatedProvide) {
      this.mockProvide = { ...updatedProvide };
      this.reloadComponent();
    },
    handleReloadProvide() {
      this.reloadComponent();
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-flex-col">
    <div class="gl-flex gl-flex-col">
      <h1 class="gl-mb-2">
        {{ s__('FE-Test|Component Viewer') }}
      </h1>
      <p class="gl-text-subtle">
        {{
          s__(
            'FE-Test|This page allows you to select and preview Vue components, edit their mock props, and see how they behave in real time.',
          )
        }}
      </p>
    </div>

    <div class="gl-border-warning gl-bg-warning gl-border gl-flex gl-flex-col gl-p-6">
      <h4 class="gl-mb-2 gl-font-bold gl-text-warning">
        {{ s__('FE-Test|Important Warnings') }}
      </h4>
      <ul class="gl-list-disc gl-pl-6">
        <li>
          {{
            s__(
              'FE-Test|Only works on some components. A fraction of the total components are available to render currently.',
            )
          }}
        </li>
      </ul>
    </div>

    <div class="gl-border-b gl-flex gl-flex-col gl-py-6">
      <h4 class="gl-mb-2">
        {{ s__('FE-Test|Select a Component') }}
      </h4>
      <p class="gl-text-subtle">
        {{
          s__(
            'FE-Test|Use this section to select a Vue component by its file path. The dropdown is searchable, making it easy to locate the component you need. This is particularly helpful when FE-Testging or iterating on specific components.',
          )
        }}
      </p>
      <label id="file-path-input-label" for="file-path-input" class="gl-mb-2 gl-text-default">
        {{ s__('FE-Test|Component Path') }}
        <gl-tooltip target="file-path-input-label" class="gl-ml-2">
          {{ s__('FE-Test|Enter the full or partial file path of your component.') }}
        </gl-tooltip>
      </label>
      <gl-collapsible-listbox
        v-model="filePath"
        :items="listboxItems"
        :searchable="true"
        :search-placeholder="s__('FE-Test|Type to find a component (e.g., header.vue)')"
        :header-text="s__('FE-Test|Available Components')"
        :reset-button-label="s__('FE-Test|Clear Selection')"
        class="gl-mb-4 gl-w-full"
        :aria-label="s__('FE-Test|Component select')"
        fluid-width
        @search="handleSearch"
      />
    </div>

    <div v-if="urlsForComponent.length" class="gl-border-b gl-py-6">
      <h4 class="gl-mb-2">{{ s__('FE-Test|Select a URL') }}</h4>
      <gl-collapsible-listbox
        key="url-listbox"
        v-model="selectedUrl"
        :items="urlListboxItems"
        :aria-label="s__('FE-Test|URL select')"
        :header-text="s__('FE-Test|Available URLs')"
        fluid-width
      />
      <p class="gl-mt-2 gl-text-subtle">
        {{ s__('FE-Test|By default, the first available URL is automatically selected.') }}
      </p>
    </div>

    <gl-alert v-if="errorMessage" :dismissible="true" variant="danger">
      {{ errorMessage }}
    </gl-alert>

    <div v-if="filePath" class="gl-flex gl-flex-col">
      <div class="gl-border-b">
        <div
          class="cursor-pointer gl-flex gl-items-center gl-justify-between gl-py-6"
          @click="mockPropsOpen = !mockPropsOpen"
        >
          <h4 class="gl-mb-0">
            {{ s__('FE-Test|Mock Props Editor') }}
          </h4>
          <span>{{ mockPropsOpen ? s__('FE-Test|Collapse') : s__('FE-Test|Expand') }}</span>
        </div>
        <gl-collapse v-model="mockPropsOpen">
          <p class="gl-mb-4 gl-text-subtle">
            {{
              s__(
                'FE-Test|Use this section to edit the mock props passed to the component. This is especially useful for testing edge cases or verifying how the component handles dynamic inputs.',
              )
            }}
          </p>
          <mock-props-editor
            :props="props"
            :provide="mockProvide"
            @update:props="handlePropsUpdate"
            @update:provide="handleProvideUpdate"
            @reload="handleReloadProvide"
          />
        </gl-collapse>
      </div>

      <div class="gl-border-b">
        <div
          class="cursor-pointer gl-flex gl-items-center gl-justify-between gl-py-6"
          @click="stylesOpen = !stylesOpen"
        >
          <h4 class="gl-mb-0">
            {{ s__('FE-Test|Applied Styles') }}
          </h4>
          <span>{{ stylesOpen ? s__('FE-Test|Collapse') : s__('FE-Test|Expand') }}</span>
        </div>
        <gl-collapse v-model="stylesOpen">
          <p class="gl-mb-4 gl-text-subtle">
            {{
              s__(
                'FE-Test|Below are the stylesheets and inline styles currently applied to this component. Stylesheets are linked resources, and inline styles are applied directly to the page.',
              )
            }}
          </p>
          <div class="gl-mb-4">
            <h5 class="gl-mb-2">{{ s__('FE-Test|Stylesheets') }}</h5>
            <ul class="gl-list-disc gl-pl-6">
              <li v-for="(sheet, index) in selectedStyles" :key="`sheet-${index}`">
                <a :href="sheet.href" target="_blank" rel="noopener noreferrer">{{ sheet.href }}</a>
              </li>
            </ul>
          </div>

          <div v-if="inlineStyles.length > 0">
            <h5 class="gl-mb-2">{{ s__('FE-Test|Inline Styles') }}</h5>
            <div v-for="(style, i) in inlineStyles" :key="`inline-style-${i}`" class="gl-mb-4">
              <h6 class="gl-mb-1 gl-text-default">
                {{ s__('FE-Test|Inline Style') }} #{{ i + 1 }}
              </h6>
              <pre class="gl-rounded gl-bg-gray-100 gl-p-3">{{ style.content }}</pre>
            </div>
          </div>
        </gl-collapse>
      </div>

      <div class="gl-border-b">
        <div class="gl-flex gl-items-center gl-justify-between gl-py-6">
          <h4 class="gl-mb-0">
            {{ s__('FE-Test|Rendered Component') }}
          </h4>
        </div>
        <p class="gl-mb-4 gl-text-subtle">
          {{
            s__(
              'FE-Test|This section renders the selected component using the provided mock props. It’s useful for testing how the component behaves and looks with different inputs.',
            )
          }}
        </p>
        <gl-loading-icon v-if="loading" size="lg" />
        <div v-else class="gl-rounded gl-border gl-p-4">
          <component-renderer
            :key="rendererKey"
            :file-path="filePath"
            :mock-props="propsForRendering"
            :mock-provide="mockProvide"
            @error="handleRendererError"
          />
        </div>
      </div>
    </div>

    <div v-else class="gl-flex gl-h-full gl-items-center gl-justify-center">
      <p class="gl-text-subtle">
        {{ s__('FE-Test|Please select a component from the list to preview.') }}
      </p>
    </div>
  </div>
</template>
