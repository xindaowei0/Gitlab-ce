<script>
// eslint-disable-next-line no-restricted-imports
import { mapActions, mapGetters, mapState } from 'vuex';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import { s__ } from '~/locale';
import NavItem from '~/super_sidebar/components/nav_item.vue';
import MenuSection from '~/super_sidebar/components/menu_section.vue';
import getBlobSearchCountQuery from '~/search/graphql/blob_search_zoekt_count_only.query.graphql';
import glFeatureFlagsMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import { RECEIVE_NAVIGATION_COUNT } from '../../store/mutation_types';
import { NAV_LINK_DEFAULT_CLASSES, NAV_LINK_COUNT_DEFAULT_CLASSES } from '../constants';

export default {
  name: 'ScopeSidebarNavigation',
  i18n: {
    countOverLimitLabel: s__('GlobalSearch|Result count is over limit.'),
  },
  components: {
    NavItem,
    MenuSection,
  },
  mixins: [glFeatureFlagsMixin()],
  data() {
    return {
      showFlyoutMenus: false,
    };
  },
  computed: {
    ...mapGetters(['navigationItems', 'currentScope']),
    ...mapState(['zoektAvailable', 'query']),
  },
  created() {
    this.fetchSidebarCount();
    this.hasZoektEnabled();
  },
  methods: {
    ...mapActions(['fetchSidebarCount']),
    showWorkItems(subitems = []) {
      return this.glFeatures.workItemScopeFrontend && subitems.length > 0;
    },
    hasZoektEnabled() {
      if (
        !(
          (this.query?.group_id || this.query?.project_id) &&
          this.glFeatures.zoektMultimatchFrontend &&
          this.zoektAvailable
        )
      ) {
        return;
      }

      this.$apollo
        .query({
          query: getBlobSearchCountQuery,
          variables: {
            search: this.query.search,
            groupId: this.query?.group_id && `gid://gitlab/Group/${this.query?.group_id}`,
            projectId: this.query?.project_id && `gid://gitlab/Project/${this.query?.project_id}`,
            regex: this.query?.regex ? JSON.parse(this.query?.regex) : false,
          },
        })
        .then(({ data }) => {
          this.$store.commit(RECEIVE_NAVIGATION_COUNT, {
            key: 'blobs',
            count: data?.blobSearch?.matchCount.toString(),
          });
        })
        .catch((error) => {
          Sentry.captureException(error);
        });
    },
  },
  NAV_LINK_DEFAULT_CLASSES,
  NAV_LINK_COUNT_DEFAULT_CLASSES,
};
</script>

<template>
  <nav data-testid="search-filter" class="gl-relative gl-py-2">
    <ul class="gl-list-none gl-px-2">
      <template v-for="item in navigationItems">
        <menu-section
          v-if="showWorkItems(item.items)"
          :key="item.id"
          :item="item"
          :separated="item.separated"
          :has-flyout="showFlyoutMenus"
          :expanded="true"
          tag="li"
        />
        <nav-item v-else :key="`navItem-${item.id}`" :item="item" />
      </template>
    </ul>
  </nav>
</template>
