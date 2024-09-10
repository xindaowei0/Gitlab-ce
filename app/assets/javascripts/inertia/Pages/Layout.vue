<script>
// import { parseBoolean } from '~/lib/utils/common_utils';
import { GlBreadcrumb } from '@gitlab/ui';
import createStore from '../../super_sidebar/components/global_search/store';
import SuperSidebar from '../../super_sidebar/components/super_sidebar.vue';

export default {
  components: {
    GlBreadcrumb,
    SuperSidebar,
  },
  provide: {
    rootPath: '/',
    toggleNewNavEndpoint: '/',
    isImpersonating: false, // parseBoolean(this.sidebarData.is_impersonating),
    commandPaletteCommands: [],
    commandPaletteLinks: [],
    contextSwitcherLinks: [],

    showTrialStatusWidget: false,
    showDuoProTrialStatusWidget: false,
    isSaas: false,
  },
  store: createStore({
    searchPath: '',
    issuesPath: '',
    mrPath: '',
    autocompletePath: '',
    searchContext: '',
    search: '',
  }),
  props: {
    breadcrumbItems: {
      type: Array,
      required: false,
      default: () => [],
    },
    sidebarData: {
      type: Object,
      required: true,
    },
  },
};
</script>

<template>
  <div>
    <header>
      <gl-breadcrumb :items="$page.props.breadcrumbs" />
    </header>
    <main>
      <super-sidebar :sidebarData="sidebarData" />
      <article>
        <slot />
      </article>
    </main>
  </div>
</template>

<style scoped>
/* TODO: This is just the bare minimum CSS to get this working. Doesn't support collapse, mobile etc yet */

#app > header,
#app > main {
  margin-left: 255px;
  padding: 1rem 2rem;
}
</style>
