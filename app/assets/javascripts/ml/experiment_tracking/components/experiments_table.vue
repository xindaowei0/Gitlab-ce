<script>
import { GlAvatarLink, GlAvatar, GlTable, GlLink, GlTooltip } from '@gitlab/ui';
import TimeAgoTooltip from '~/vue_shared/components/time_ago_tooltip.vue';
import { s__ } from '~/locale';

export default {
  name: 'ExperimentsTable',
  components: {
    GlAvatarLink,
    GlTable,
    TimeAgoTooltip,
    GlAvatar,
    GlLink,
  },
  directives: {
    GlTooltip,
  },
  props: {
    items: {
      type: Array,
      required: true,
    },
  },
  computed: {
    computedFields() {
      return [
        { key: 'nameColumn', label: s__('MlExperimentTracking|Name') },
        {
          key: 'candidateCountColumn',
          label: s__('MlExperimentTracking|Number of runs'),
        },
        { key: 'creatorColumn', label: s__('MlExperimentTracking|Creator') },
        { key: 'lastActivityColumn', label: s__('MlExperimentTracking|Last activity') },
      ];
    },
  },
  methods: {},
};
</script>

<template>
  <gl-table class="fixed" :sticky-header="false" :items="items" :fields="computedFields">
    <template #cell(nameColumn)="{ value: experiment }">
      <gl-link :href="experiment.path">
        {{ experiment.name }}
      </gl-link>
    </template>
    <template #cell(creatorColumn)="{ value: creator }">
      <gl-avatar-link
        v-if="creator"
        :href="creator.webUrl"
        :title="creator.name"
        class="js-user-link gl-text-subtle"
        :data-user-id="creator.iid"
      >
        <gl-avatar :src="creator.avatarUrl" :size="16" :entity-name="creator.name" class="mr-2" />
        {{ creator.name }}
      </gl-avatar-link>
    </template>
    <template #cell(lastActivityColumn)="{ value: updatedAt }">
      <time-ago-tooltip :time="updatedAt" />
    </template>
  </gl-table>
</template>
