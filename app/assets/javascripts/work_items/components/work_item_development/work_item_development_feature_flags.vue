<script>
import { GlIcon, GlTooltip, GlLink } from '@gitlab/ui';
import { __ } from '~/locale';

export default {
  components: {
    GlIcon,
    GlTooltip,
    GlLink,
  },
  props: {
    workItemDevWidget: {
      type: Object,
      required: true,
    },
  },
  computed: {
    featureFlags() {
      const flags = this.workItemDevWidget?.featureFlags?.nodes || [];
      return this.sortFlagsList(flags);
    },
  },
  methods: {
    sortFlagsList(flags) {
      const sortedByRelationshipDate = [...flags].reverse();
      const activeFlags = sortedByRelationshipDate.filter((flag) => flag.active);
      const inactiveFlags = sortedByRelationshipDate.filter((flag) => !flag.active);

      return [...activeFlags, ...inactiveFlags];
    },
    icon({ active }) {
      return active ? 'feature-flag' : 'feature-flag-disabled';
    },
    iconColor({ active }) {
      return active ? 'gl-text-blue-500' : 'gl-text-gray-500';
    },
    flagStatus(flag) {
      return flag.active ? __('Enabled') : __('Disabled');
    },
  },
};
</script>

<template>
  <div class="gl-mb-3">
    <ul class="content-list">
      <li
        v-for="(flag, i) in featureFlags"
        :key="flag.id"
        ref="flagInfo"
        class="!gl-border-b-0 !gl-p-0"
      >
        <div class="gl-mb-2 gl-flex gl-items-center gl-justify-between gl-gap-2 gl-p-3 gl-pl-0">
          <gl-link
            :href="flag.path"
            class="gl-truncate gl-text-gray-900 hover:gl-text-gray-900 hover:gl-underline"
          >
            <gl-icon :name="icon(flag)" :class="iconColor(flag)" />
            {{ flag.name }}
          </gl-link>
          <gl-tooltip :target="() => $refs.flagInfo[i]" placement="top">
            <span class="gl-font-bold"> {{ __('Feature flag') }} </span><br />
            <span>{{ flag.name }} {{ flag.reference }}</span
            ><br />
            <span class="gl-text-gray-500">{{ flagStatus(flag) }}</span>
          </gl-tooltip>
        </div>
      </li>
    </ul>
  </div>
</template>
