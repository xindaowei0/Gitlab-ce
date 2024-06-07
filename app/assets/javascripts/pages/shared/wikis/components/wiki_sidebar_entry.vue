<script>
import { GlIcon, GlButton } from '@gitlab/ui';
import { s__, sprintf } from '~/locale';

export default {
  name: 'WikiSidebarEntry',
  components: {
    GlIcon,
    GlButton,
  },
  inject: ['canCreate'],
  props: {
    page: {
      type: Object,
      required: true,
    },
  },
  computed: {
    plusButtonTooltip() {
      return sprintf(s__('Wiki|Create a new page under "%{page_title}"'), {
        page_title: this.page.title || this.page.slug,
      });
    },
    currentPath() {
      return window.location.pathname;
    },
  },
  methods: {
    toggleCollapsed() {
      this.$refs.entry.classList.toggle('collapsed');
    },
  },
};
</script>
<template>
  <li dir="auto" :data-testid="page.children.length ? 'wiki-directory-content' : ''">
    <span
      ref="entry"
      class="gl-relative gl-flex gl-items-center wiki-list gl-px-3 gl-rounded-base gl-cursor-pointer"
      data-testid="wiki-list"
      :class="{ active: page.path === currentPath }"
      @click="toggleCollapsed"
    >
      <a
        :href="page.path"
        class="gl-str-truncated"
        :data-qa-page-name="page.title || page.slug"
        :data-testid="page.children.length ? 'wiki-dir-page-link' : 'wiki-page-link'"
        @click.stop
      >
        {{ page.title || page.slug }}
      </a>
      <gl-button
        v-if="canCreate"
        icon="plus"
        size="small"
        category="tertiary"
        :href="`${page.path}/{new_page_title}`"
        class="wiki-list-create-child-button gl-ml-2 has-tooltip"
        :title="plusButtonTooltip"
        :aria-label="plusButtonTooltip"
      />

      <gl-icon
        v-if="page.children.length"
        name="chevron-right"
        class="js-wiki-list-expand-button wiki-list-expand-button gl-ml-2 gl-absolute gl-right-2"
      />
      <gl-icon
        v-if="page.children.length"
        name="chevron-down"
        class="js-wiki-list-collapse-button wiki-list-collapse-button gl-ml-2 gl-absolute gl-right-2"
      />
    </span>

    <ul v-if="page.children.length" dir="auto">
      <wiki-sidebar-entry v-for="(child, index) in page.children" :key="index" :page="child" />
    </ul>
  </li>
</template>
