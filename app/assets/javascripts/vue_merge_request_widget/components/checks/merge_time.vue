<script>
import { s__, sprintf } from '~/locale';
import { localeDateFormat } from '~/lib/utils/datetime_utility';
import StatusIcon from '../widget/status_icon.vue';

const dateFormatter = localeDateFormat.asDateTime;

const ICON_NAMES = {
  failed: 'failed',
  inactive: 'neutral',
  success: 'success',
  warning: 'warning',
};

export default {
  name: 'MergeChecksMergeTime',
  components: {
    StatusIcon,
  },
  props: {
    check: {
      type: Object,
      required: true,
    },
    mr: {
      type: Object,
      required: false,
      default: () => ({}),
    },
  },
  computed: {
    iconName() {
      return ICON_NAMES[this.check.status.toLowerCase()];
    },
    failureReason() {
      return sprintf(s__('mrWidget|Must be merged after %{mergeAfter}'), {
        mergeAfter: dateFormatter.format(this.mr.mergeAfter),
      });
    },
  },
};
</script>

<template>
  <div class="gl-py-3 gl-pl-7 gl-pr-4">
    <div class="gl-flex">
      <status-icon :icon-name="iconName" :level="2" />
      <div class="gl-w-full gl-min-w-0">
        <div class="gl-flex">{{ failureReason }}</div>
      </div>
    </div>
  </div>
</template>
