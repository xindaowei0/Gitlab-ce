<script>
import { GlTabs, GlTab, GlBadge, GlSprintf } from '@gitlab/ui';
import { __ } from '~/locale';
import { PROJECT_DASHBOARD_TABS, CONTRIBUTED_TAB } from 'ee_else_ce/projects/your_work/constants';

export default {
  name: 'YourWorkProjectsApp',
  i18n: {
    heading: __('Projects'),
    activeTab: __('Active tab: %{tab}'),
  },
  components: {
    GlTabs,
    GlTab,
    GlBadge,
    GlSprintf,
  },
  data() {
    return {
      activeTabIndex: 0,
    };
  },
  computed: {
    formattedTabs() {
      return PROJECT_DASHBOARD_TABS.map((tab) => ({ ...tab, count: 0 }));
    },
  },
  created() {
    this.setActiveTabIndex();
  },
  methods: {
    setActiveTabIndex() {
      const tab = this.$route.params.tab || CONTRIBUTED_TAB.value;
      this.activeTabIndex = PROJECT_DASHBOARD_TABS.findIndex(({ value }) => value === tab);
    },
    setTabInUrl() {
      const tab = PROJECT_DASHBOARD_TABS[this.activeTabIndex] || CONTRIBUTED_TAB;

      this.$router.push({ path: `/dashboard/projects/${tab.value}` });
    },
    onTabUpdate(index) {
      // This return will prevent us overwriting the root `/` and `/dashboard/projects` paths
      // when we don't need to.
      if (index === this.activeTabIndex) return;

      this.activeTabIndex = index;
      this.setTabInUrl();
    },
  },
};
</script>

<template>
  <div>
    <h1 class="page-title gl-font-size-h-display gl-mt-5">{{ $options.i18n.heading }}</h1>

    <gl-tabs :value="activeTabIndex" @input="onTabUpdate">
      <gl-tab v-for="tab in formattedTabs" :key="tab.text">
        <template #title>
          <span data-testid="projects-dashboard-tab-title">
            <span>{{ tab.text }}</span>
            <gl-badge size="sm" class="gl-tab-counter-badge">{{ tab.count }}</gl-badge>
          </span>
        </template>

        <gl-sprintf :message="$options.i18n.activeTab">
          <template #tab>
            {{ tab.text }}
          </template>
        </gl-sprintf>
      </gl-tab>
    </gl-tabs>
  </div>
</template>
