<script>
export default {
  name: 'IssueWeightCount',
  props: {
    issueWeight: {
      type: Number,
      required: false,
      default: 0,
    },
    maxIssueWeight: {
      type: Number,
      required: false,
      default: 0,
    },
  },
  computed: {
    isMaxLimitSet() {
      return this.maxIssueWeight !== 0;
    },
    issuesExceedMax() {
      return this.isMaxLimitSet && this.issueWeight > this.maxIssueWeight;
    },
  },
};
</script>

<template>
  <div class="weight-count text-nowrap">
    <span :class="{ 'gl-text-red-700': issuesExceedMax }" data-testid="board-weight-count">
      {{ issueWeight }}
    </span>
    <span v-if="isMaxLimitSet" class="max-issue-size">
      <!-- eslint-disable @gitlab/vue-require-i18n-strings -->
      {{ `/ ${maxIssueWeight}` }}
      <!-- eslint-enable @gitlab/vue-require-i18n-strings -->
    </span>
  </div>
</template>
