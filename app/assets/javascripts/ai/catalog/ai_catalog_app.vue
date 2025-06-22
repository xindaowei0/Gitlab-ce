<script>
import AiCatalogNavTabs from './components/ai_catalog_nav_tabs.vue';

export default {
  name: 'AiCatalogApp',
  components: {
    AiCatalogNavTabs,
  },
};
</script>

<template>
  <div>
    <h1>{{ s__('AI|AI Catalog') }}</h1>
    <ai-catalog-nav-tabs />
    <router-view />
  </div>
</template>
