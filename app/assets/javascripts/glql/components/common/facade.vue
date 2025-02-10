<script>
import { GlAlert, GlButton } from '@gitlab/ui';
import { __, sprintf } from '~/locale';
import { renderMarkdown } from '~/notes/utils';
import SafeHtml from '~/vue_shared/directives/safe_html';
import { sha256 } from '~/lib/utils/text_utility';
import { InternalEvents } from '~/tracking';
import glFeatureFlagsMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import { executeAndPresentQuery, presentPreview } from '../../core';
import Counter from '../../utils/counter';

const MAX_GLQL_BLOCKS = 20;

export default {
  name: 'GlqlFacade',
  components: {
    GlAlert,
    GlButton,
  },
  directives: {
    SafeHtml,
  },
  mixins: [InternalEvents.mixin(), glFeatureFlagsMixin()],
  props: {
    query: {
      required: true,
      type: String,
    },
  },
  data() {
    return {
      loadOnClick: true,

      presenterPreview: null,
      presenterComponent: null,
      error: {
        title: null,
        message: null,
        action: null,
      },

      // eslint-disable-next-line @gitlab/require-i18n-strings
      preClasses: `code highlight ${gon.user_color_scheme}`,
    };
  },
  watch: {
    loadOnClick: {
      immediate: true,
      handler(newValue) {
        if (!newValue && this.checkGlqlBlocks()) {
          this.setupIntersectionObserver();
          this.presentPreview();
        }
      },
    },
  },
  async mounted() {
    this.loadOnClick = this.glFeatures.glqlLoadOnClick;
  },
  methods: {
    setupIntersectionObserver() {
      const options = {
        root: null,
        rootMargin: '0px',
        threshold: 0.1,
      };

      const observer = new IntersectionObserver((entries) => {
        if (entries[0].isIntersecting) {
          this.loadPresenterComponent();
          observer.unobserve(this.$el);
        }
      }, options);

      observer.observe(this.$el);
    },

    async loadPresenterComponent() {
      try {
        this.presenterComponent = await executeAndPresentQuery(this.query);
        this.trackRender();
      } catch (error) {
        this.handleQueryError(error.message);
      }
    },

    async presentPreview() {
      this.dismissAlert();

      try {
        this.presenterPreview = await presentPreview(this.query);
      } catch (error) {
        this.handleQueryError(error.message);
      }
    },

    checkGlqlBlocks() {
      try {
        this.$options.numGlqlBlocks.increment();
        return true;
      } catch (e) {
        this.handleLimitError();
        return false;
      }
    },

    handleQueryError(message) {
      this.error = { ...this.$options.i18n.glqlDisplayError, message };
    },
    handleLimitError() {
      this.error = this.$options.i18n.glqlLimitError;
    },
    dismissAlert() {
      this.error = {};
    },
    renderMarkdown,
    async trackRender() {
      try {
        this.trackEvent('render_glql_block', { label: await sha256(this.query) });
      } catch (e) {
        // ignore any tracking errors
      }
    },
  },
  safeHtmlConfig: { ALLOWED_TAGS: ['code'] },
  i18n: {
    glqlDisplayError: {
      title: __('An error occurred when trying to display this GLQL block:'),
    },
    glqlLimitError: {
      title: sprintf(
        __(
          'Only %{n} GLQL blocks can be automatically displayed on a page. Click the button below to manually display this block.',
        ),
        { n: MAX_GLQL_BLOCKS },
      ),
      action: __('Display block'),
    },
    loadGlqlView: __('Load GLQL view'),
  },
  numGlqlBlocks: new Counter(MAX_GLQL_BLOCKS),
};
</script>
<template>
  <div data-testid="glql-facade">
    <gl-alert
      v-if="error.title || error.message"
      variant="warning"
      class="gl-mb-3"
      :primary-button-text="error.action"
      @dismiss="dismissAlert"
      @primaryAction="loadPresenterComponent"
    >
      {{ error.title }}
      <ul v-if="error.message" class="!gl-mb-0">
        <li v-safe-html:[$options.safeHtmlConfig]="renderMarkdown(error.message)"></li>
      </ul>
    </gl-alert>

    <div v-if="loadOnClick" class="markdown-code-block gl-relative">
      <pre :class="preClasses"><gl-button
        class="gl-font-regular gl-absolute gl-z-1 gl-top-2/4 gl-left-2/4"
        style="transform: translate(-50%, -50%)"
        :aria-label="$options.i18n.loadGlqlView"
        @click="loadOnClick = false"
      >
        {{ $options.i18n.loadGlqlView }}
      </gl-button><code class="gl-opacity-2">{{ query.trim() }}</code></pre>
    </div>
    <component :is="presenterComponent" v-else-if="presenterComponent" />
    <component :is="presenterPreview" v-else-if="presenterPreview" />
  </div>
</template>
