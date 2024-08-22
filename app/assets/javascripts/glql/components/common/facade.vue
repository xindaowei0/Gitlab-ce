<script>
import { GlAlert, GlLoadingIcon } from '@gitlab/ui';
import { __ } from '~/locale';
import Executor from '../../core/executor';
import Presenter from '../../core/presenter';

const MAX_GLQL_BLOCKS = 10;
let numGlqlBlocks = 0;

export default {
  name: 'GlqlFacade',
  components: {
    GlAlert,
    GlLoadingIcon,
  },
  props: {
    query: {
      required: true,
      type: String,
    },
  },
  data() {
    return {
      presenterComponent: null,
      loading: true,
      error: null,

      // eslint-disable-next-line @gitlab/require-i18n-strings
      preClasses: `code highlight ${gon.user_color_scheme}`,
    };
  },
  async mounted() {
    try {
      this.checkGlqlBlocks();
      await this.presentQuery();
    } catch (error) {
      this.error = error;
    } finally {
      this.loading = false;
    }
  },
  methods: {
    async tryAgain() {
      this.dismissAlert();
      this.loading = true;

      try {
        await this.presentQuery();
      } catch (error) {
        this.error = error;
      } finally {
        this.loading = false;
      }
    },
    checkGlqlBlocks() {
      if (numGlqlBlocks >= MAX_GLQL_BLOCKS) {
        throw new Error(
          __('Maximum number of GLQL blocks exceeded. Only 10 blocks can be displayed per page.'),
        );
      }

      numGlqlBlocks += 1;
    },
    async presentQuery() {
      const executor = await new Executor().init();
      const { data, config } = await executor.compile(this.query).execute();
      const { component } = new Presenter().init({
        data: (data.project || data.group).issues,
        config,
      });

      this.presenterComponent = component;
    },
    dismissAlert() {
      this.error = null;
    },
  },
};
</script>
<template>
  <div>
    <gl-alert
      v-if="error"
      variant="danger"
      class="gl-mb-3"
      :primary-button-text="__('Try again')"
      @dismiss="dismissAlert"
      @primaryAction="tryAgain"
    >
      {{ __('An error occurred when trying to display this GLQL block:') }}
      <ul>
        <li>{{ error }}</li>
      </ul>
    </gl-alert>

    <component :is="presenterComponent" v-if="presenterComponent" />
    <div v-else class="gl-relative markdown-code-block">
      <gl-loading-icon
        v-if="loading"
        size="lg"
        class="gl-absolute gl-z-2 gl-top-1/2 gl-left-1/2 -gl-translate-x-1/2 -gl-translate-y-1/2"
      />
      <pre
        :class="preClasses"
      ><code :class="{ 'gl-text-secondary gl-opacity-5': loading }">{{ query.trim() }}</code></pre>
    </div>
  </div>
</template>
