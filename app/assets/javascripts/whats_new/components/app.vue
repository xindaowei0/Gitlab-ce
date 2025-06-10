<script>
import {
  GlDrawer,
  GlInfiniteScroll,
  GlResizeObserverDirective,
  GlTabs,
  GlTab,
  GlButton,
  GlLink,
  GlIcon,
  GlCard,
  GlBadge,
  GlTooltipDirective,
} from '@gitlab/ui';
// eslint-disable-next-line no-restricted-imports
import { mapState, mapActions } from 'vuex';
import Tracking from '~/tracking';
import { getContentWrapperHeight } from '~/lib/utils/dom_utils';
import { __ } from '~/locale';
import { DOCS_URL, PROMO_URL, visitUrl } from 'jh_else_ce/lib/utils/url_utility';
import GitlabVersionCheckBadge from 'jh_else_ce/gitlab_version_check/components/gitlab_version_check_badge.vue';
import { getDrawerBodyHeight } from '../utils/get_drawer_body_height';
import Feature from './feature.vue';
import SkeletonLoader from './skeleton_loader.vue';

const trackingMixin = Tracking.mixin();

export default {
  components: {
    GlDrawer,
    GlInfiniteScroll,
    GlTabs,
    GlTab,
    GlButton,
    GlLink,
    GlIcon,
    GlBadge,
    SkeletonLoader,
    Feature,
    GlCard,
    GitlabVersionCheckBadge,
  },
  directives: {
    GlResizeObserver: GlResizeObserverDirective,
    GlTooltip: GlTooltipDirective,
  },
  mixins: [trackingMixin],
  inject: {
    sidebarData: {
      default: () => null,
    },
  },
  props: {
    versionDigest: {
      type: String,
      required: false,
      default: undefined,
    },
  },
  data() {
    return {
      activeTab: 0, // 0 for Support, 1 for What's new
    };
  },
  computed: {
    ...mapState(['open', 'features', 'pageInfo', 'drawerBodyHeight', 'fetching']),
    getDrawerHeaderHeight() {
      return getContentWrapperHeight();
    },
    supportLinks() {
      // Complete parity with help_center.vue links
      const links = [
        {
          text: __('Knowledge base'),
          href: '/help',
          description: __('Get help with GitLab features and functionality'),
        },
        {
          text: __('GitLab documentation'),
          href: DOCS_URL,
          description: __('Browse our comprehensive documentation'),
        },
        {
          text: __('Compare GitLab plans'),
          href: `${PROMO_URL}/pricing/`,
          description: __('Find the right plan for your needs'),
        },
        {
          text: __('GitLab community forum'),
          href: `${PROMO_URL.replace(__('about.'), __('forum.'))}/`,
          description: __('Get help from the GitLab community'),
        },
        {
          text: __('Contribute to GitLab'),
          href: `${PROMO_URL}/community/contribute/`,
          description: __('Help make GitLab better'),
        },
        {
          text: __('Provide feedback'),
          href: `${PROMO_URL}/submit-feedback/`,
          description: __('Share your thoughts and suggestions'),
        },
      ];

      return links.filter((link) => link.href);
    },
    gitlabVersion() {
      // Get version from window.gon.version (reliable source)
      try {
        if (typeof window !== 'undefined' && window.gon && window.gon.version) {
          return window.gon.version;
        }
      } catch (e) {
        // Ignore errors
      }

      return null;
    },
    versionCheckSeverity() {
      // For now, always return 'success' (Up to date)
      // In production, this would be the actual status from the API
      return 'success';
    },
  },
  mounted() {
    this.openDrawer(this.versionDigest);
    if (this.activeTab === 1) {
      this.fetchFreshItems();
    }

    const body = document.querySelector('body');
    const { namespaceId } = body.dataset;

    this.track('click_whats_new_drawer', {
      label: 'namespace_id',
      value: namespaceId,
      property: 'navigation_top',
    });
  },
  methods: {
    ...mapActions(['openDrawer', 'closeDrawer', 'fetchItems', 'setDrawerBodyHeight']),
    bottomReached() {
      const page = this.pageInfo.nextPage;
      if (page) {
        this.fetchFreshItems(page);
      }
    },
    focusDrawer() {
      this.$refs.drawer.$el.focus();
    },
    handleResize() {
      const height = getDrawerBodyHeight(this.$refs.drawer.$el);
      this.setDrawerBodyHeight(height);
    },
    fetchFreshItems(page) {
      const { versionDigest } = this;
      this.fetchItems({ page, versionDigest });
    },
    onTabChange(tabIndex) {
      this.activeTab = tabIndex;

      // Fetch items when switching to What's new tab if not already fetched
      if (tabIndex === 1 && (!this.features || this.features.length === 0) && !this.fetching) {
        this.fetchFreshItems();
      }

      // Track tab switches
      const body = document.querySelector('body');
      const { namespaceId } = body.dataset;

      this.track('click_drawer_tab', {
        label: 'tab_name',
        value: tabIndex === 0 ? 'support' : 'whats_new',
        property: 'drawer_navigation',
        extra: {
          namespace_id: namespaceId,
        },
      });
    },
    openKeyboardShortcuts() {
      // Trigger the keyboard shortcuts modal
      const shortcutsButton = document.querySelector('.js-shortcuts-modal-trigger');
      if (shortcutsButton) {
        shortcutsButton.click();
      }

      this.track('click_keyboard_shortcuts', {
        label: 'drawer_footer',
        property: 'help_drawer',
      });
    },
    openGetHelp() {
      const supportPath = this.sidebarData?.support_path;
      if (supportPath) {
        visitUrl(supportPath, true);

        this.track('click_get_help', {
          label: 'drawer_footer',
          property: 'help_drawer',
        });
      }
    },
    trackSupportLink(linkText) {
      this.track('click_support_link', {
        label: linkText.toLowerCase().replace(/\s+/g, '_'),
        property: 'support_tab',
      });
    },
  },
};
</script>

<template>
  <div>
    <gl-drawer
      ref="drawer"
      v-gl-resize-observer="handleResize"
      aria-labelledby="drawer-heading"
      tabindex="0"
      class="whats-new-drawer gl-leading-reset focus:gl-focus"
      :header-height="getDrawerHeaderHeight"
      :z-index="800"
      :open="open"
      @opened="focusDrawer"
      @close="closeDrawer"
    >
      <template #title>
        <h2 id="drawer-heading" class="page-title gl-heading-2-fixed gl-my-2">
          {{ __('Help center') }}
        </h2>
      </template>

      <div class="gl-flex gl-h-full gl-flex-col !gl-p-0">
        <gl-tabs v-model="activeTab" justified class="gl-flex-grow-1" @input="onTabChange">
          <gl-tab :title="__('Support')">
            <div class="gl-flex gl-flex-col gl-gap-6 gl-p-4">
              <div>
                <p class="gl-font-bold">{{ __('Featured') }}</p>
                <gl-card
                  header-class="custom-gradient-progress"
                  body-class="gl-bg-feedback-success"
                >
                  <template #header>
                    <div class="gl-flex gl-items-center">
                      <span class="gl-grow">{{ __('Testing an announcement') }}</span>
                      <gl-badge variant="info">
                        {{ __('New') }}
                      </gl-badge>
                    </div>
                  </template>
                  <template #default>
                    <div class="gl-min-h-20">
                      <span>{{ __("Here's the info on the big news") }}</span>
                    </div>
                  </template>
                </gl-card>
              </div>

              <!-- Show version section with live version -->
              <div v-if="gitlabVersion">
                <p class="gl-font-bold">{{ __('Version') }}</p>
                <div class="gl-flex gl-flex-col gl-space-y-3">
                  <span class="gl-font-weight-semibold gl-text-gray-900">
                    {{ __('GitLab') }} {{ gitlabVersion }} 🚀
                  </span>
                  <div v-if="versionCheckSeverity" class="gl-mb-3">
                    <gitlab-version-check-badge :status="versionCheckSeverity" />
                  </div>
                </div>
              </div>

              <!-- Support Links -->
              <div>
                <p class="gl-font-bold">{{ __('Resources') }}</p>
                <div class="gl-space-y-3">
                  <gl-link
                    v-for="link in supportLinks"
                    :key="link.text"
                    :href="link.href"
                    target="_blank"
                    class="gl-text-decoration-none gl-border gl-flex gl-items-center gl-rounded-base gl-border-default gl-p-3 gl-text-default"
                    @click="trackSupportLink(link.text)"
                  >
                    <div class="gl-flex-grow">
                      <div class="gl-font-weight-semibold gl-mb-1">{{ link.text }}</div>
                      <div class="gl-text-sm gl-text-subtle">{{ link.description }}</div>
                    </div>
                    <gl-icon name="external-link" class="gl-fill-icon-subtle" />
                  </gl-link>
                </div>
              </div>
            </div>
          </gl-tab>

          <gl-tab :title="__('What\'s new')">
            <template v-if="features.length || !fetching">
              <gl-infinite-scroll
                :fetched-items="features.length"
                :max-list-height="drawerBodyHeight"
                class="gl-p-0"
                @bottomReached="bottomReached"
              >
                <template #items>
                  <feature v-for="feature in features" :key="feature.name" :feature="feature" />
                </template>
              </gl-infinite-scroll>
            </template>
            <div v-else class="gl-mt-5">
              <skeleton-loader />
              <skeleton-loader />
            </div>
          </gl-tab>
        </gl-tabs>
      </div>

      <template #footer>
        <div class="gl-flex gl-items-center gl-justify-between">
          <gl-button
            v-gl-tooltip
            :title="__('Keyboard shortcuts (?)')"
            icon="keyboard"
            @click="openKeyboardShortcuts"
          />

          <gl-button category="primary" @click="openGetHelp">
            {{ __('Get support') }}
            <gl-icon name="external-link" class="gl-ml-1" />
          </gl-button>
        </div>
      </template>
    </gl-drawer>
    <div
      v-if="open"
      class="help-center-modal-backdrop modal-backdrop"
      style="z-index: 799"
      @click="closeDrawer"
    ></div>
  </div>
</template>
