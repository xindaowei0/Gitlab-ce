<script>
import { GlIcon } from '@gitlab/ui';
import { RELATION_STATUS } from './constants';

export default {
  name: 'ImportHistoryTableRowRelations',
  components: { GlIcon },
  props: {
    relations: {
      type: Array,
      required: true,
    },
  },
  methods: {
    getIconProps(relation) {
      const { status } = relation;
      return RELATION_STATUS[status];
    },
  },
};
</script>

<template>
  <ul class="gl-m-0 gl-flex gl-list-none gl-flex-col gl-gap-3 gl-p-0">
    <li
      v-for="relation in relations"
      :key="relation.name"
      class="gl-flex gl-w-34 gl-items-center gl-gap-2"
    >
      <gl-icon v-if="relation.status" v-bind="getIconProps(relation)" />
      <div class="gl-flex-grow">{{ relation.name }}</div>
      <div v-if="relation.totalItems">{{ relation.completedItems }}/{{ relation.totalItems }}</div>
    </li>
  </ul>
</template>
