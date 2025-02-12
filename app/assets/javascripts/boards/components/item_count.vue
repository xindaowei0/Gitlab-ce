<script>
export default {
  name: 'IssueCount',
  props: {
    maxCount: {
      type: Number,
      required: false,
      default: 0,
    },
    currentCount: {
      type: Number,
      required: false,
      default: 0,
    },
  },
  computed: {
    isMaxLimitSet() {
      return this.maxCount !== 0;
    },
    issuesExceedMax() {
      return this.isMaxLimitSet && this.currentCount > this.maxCount;
    },
  },
};
</script>

<template>
  <div class="item-count text-nowrap">
    <span :class="{ 'gl-text-red-700': issuesExceedMax }" data-testid="board-items-count">
      {{ currentCount }}
    </span>
    <span v-if="isMaxLimitSet" class="max-issue-size">
      <!-- eslint-disable @gitlab/vue-require-i18n-strings -->
      {{ `/ ${maxCount}` }}
      <!-- eslint-enable @gitlab/vue-require-i18n-strings -->
    </span>
  </div>
</template>
