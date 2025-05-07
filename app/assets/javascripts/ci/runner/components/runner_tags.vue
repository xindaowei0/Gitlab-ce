<script>
import RunnerTag from './runner_tag.vue';

export default {
  components: {
    RunnerTag,
  },
  props: {
    tagList: {
      type: Array,
      required: false,
      default: () => [],
    },
    limit: {
      type: Number,
      required: false,
      default: Infinity,
    },
  },
  data() {
    return {
      collapsed: true,
    };
  },
  computed: {
    limitedTags() {
      return this.tagList.slice(0, this.limit);
    },
    visibleTags() {
      if (this.collapsed) {
        if (this.tagList.length - this.limitedTags.length <= 1) {
          return this.tagList; // don't collapse list if only 1 hidden tag is left
        }
        return this.limitedTags;
      }
      return this.tagList;
    },
    collapsedCount() {
      return this.tagList.length - this.limitedTags.length;
    },
  },
  methods: {
    toggleCollapsed() {
      this.collapsed = !this.collapsed;
    },
  },
};
</script>
<template>
  <span v-if="visibleTags && visibleTags.length">
    <runner-tag v-for="tag in visibleTags" :key="tag" class="gl-mr-1" :tag="tag" />
    <runner-tag
      v-if="collapsedCount > 1"
      class="gl-cursor-pointer gl-italic"
      :tooltip="collapsed ? `Show ${collapsedCount} more tags` : `Hide ${collapsedCount} tags`"
      :tag="collapsed ? `+${collapsedCount} tags` : '-'"
      @click="toggleCollapsed"
    />
  </span>
</template>
