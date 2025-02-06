<script>
import { GlCollapsibleListbox, GlFormGroup } from '@gitlab/ui';
import { getMonthNames } from '~/lib/utils/datetime_utility';
import MinutesUsagePerMonth from './components/minutes_usage_per_month.vue';
import MinutesUsageByNamespace from './components/minutes_usage_by_namespace.vue';

export default {
  components: {
    GlCollapsibleListbox,
    GlFormGroup,
    MinutesUsagePerMonth,
    MinutesUsageByNamespace,
  },
  data() {
    const lastResetDate = new Date(); // TODO: Get last reset date
    const month = lastResetDate.getUTCMonth();

    return {
      selectedMonth: month, // 0-based month index
    };
  },
  computed: {
    months() {
      return getMonthNames().map((month, index) => ({
        text: month,
        value: index,
      }));
    },
    selectedMonthName() {
      return getMonthNames()[this.selectedMonth];
    },
  },
};
</script>
<template>
  <div>
    <h2 class="gl-heading-2 gl-my-3" data-testid="overview-subtitle">
      {{ __('Instance runner usage') }}
    </h2>
    <section class="gl-my-5">
      <h3 class="gl-heading-3 gl-mb-3">{{ s__('UsageQuota|Usage by month') }}</h3>
      <div class="gl-my-4 gl-flex">
        <gl-form-group class="gl-mr-4" :label="s__('UsageQuota|Filter chart by year')">
          <gl-collapsible-listbox />
        </gl-form-group>
        <gl-form-group :label="s__('UsageQuota|Filter list by runner')">
          <gl-collapsible-listbox />
        </gl-form-group>
      </div>
      <minutes-usage-per-month />
    </section>
    <section class="gl-my-5">
      <h3 class="gl-heading-3 gl-mb-3">{{ s__('UsageQuota|Usage by namespace') }}</h3>
      <div class="gl-my-4 gl-flex">
        <gl-form-group class="gl-mr-4" :label="s__('UsageQuota|Filter list by month')">
          <gl-collapsible-listbox
            v-model="selectedMonth"
            :items="months"
            data-testid="filter-usage-month-dropdown"
          />
        </gl-form-group>
        <gl-form-group :label="s__('UsageQuota|Filter list by runner')">
          <gl-collapsible-listbox />
        </gl-form-group>
      </div>
      <minutes-usage-by-namespace />
    </section>
  </div>
</template>
