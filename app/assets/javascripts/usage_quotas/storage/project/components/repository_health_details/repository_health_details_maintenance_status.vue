<script>
import { GlIcon, GlCard } from '@gitlab/ui';
import { GlSingleStat } from '@gitlab/ui/src/charts';
import { formatDate, getTimeago } from '~/lib/utils/datetime_utility';
import { LONG_DATE_FORMAT_WITH_TZ } from '~/vue_shared/constants';

export default {
  name: 'RepositoryHealthMaintenanceStatus',
  components: {
    GlIcon,
    GlCard,
    GlSingleStat,
  },
  props: {
    healthDetails: {
      type: Object,
      required: true,
    },
  },
  computed: {
    objects() {
      return this.healthDetails?.objects || {};
    },
    lastFullRepack() {
      const timeInSeconds = this.healthDetails?.lastFullRepack?.seconds;

      return timeInSeconds ? new Date(timeInSeconds * 1000) : null;
    },
  },
  formatDate,
  getTimeago,
  LONG_DATE_FORMAT_WITH_TZ,
};
</script>

<template>
  <div class="gl-my-6">
    <h6 class="gl-mb-5">
      <gl-icon name="work" class="gl-mr-3" />{{ s__('UsageQuota|Maintenance status') }}
    </h6>
    <div class="gl-grid gl-gap-4 md:gl-grid-cols-2">
      <gl-card class="gl-bg-white">
        <gl-single-stat
          :value="$options.getTimeago().format(lastFullRepack)"
          :title="s__('UsageQuota|References')"
          :should-animate="false"
        />
        <p class="gl-mb-0 gl-mt-2 gl-text-subtle">
          {{ $options.formatDate(lastFullRepack, $options.LONG_DATE_FORMAT_WITH_TZ) }}
        </p>
      </gl-card>
      <gl-card class="gl-bg-white">
        <p class="gl-text-sm gl-font-300">{{ s__('UsageQuota|Object packing') }}</p>
        <div class="gl-grid gl-grid-cols-3 gl-gap-4">
          <div class="gl-mx-auto gl-text-center">
            <p class="gl-text-600-fixed gl-font-bold">{{ objects.packfileCount || 0 }}</p>
            <p class="gl-text-sm gl-font-300">{{ s__('UsageQuota|Packfiles') }}</p>
          </div>
          <div class="gl-mx-auto gl-text-center">
            <p class="gl-text-600-fixed gl-font-bold">{{ objects.cruftCount || 0 }}</p>
            <p class="gl-text-sm gl-font-300">{{ s__('UsageQuota|Cruft packs') }}</p>
          </div>
          <div class="gl-mx-auto gl-text-center">
            <p class="gl-text-600-fixed gl-font-bold">{{ objects.looseObjectsCount || 0 }}</p>
            <p class="gl-text-sm gl-font-300">{{ s__('UsageQuota|Loose objects') }}</p>
          </div>
        </div>
      </gl-card>
    </div>
  </div>
</template>
