<script>
import { __ } from '~/locale';
import { buildPools } from './object_pools';

function subtractArrays(arr1, arr2) {
  const setB = new Set(arr2);
  return arr1.filter((item) => !setB.has(item));
}

export default {
  name: 'LocalBoard',
  props: {
    workItemListData: {
      type: Array,
      required: true,
    },
  },
  data() {
    return {
      pools: buildPools(this.workItemListData),
      groupBy: 'label',
      hideEmpty: false,
    };
  },
  computed: {
    groups() {
      switch (this.groupBy) {
        case 'label':
          return this.labelGroups().filter((g) => (this.hideEmpty ? g.items.length > 0 : true));
        case 'assignee':
          return this.assigneeGroups().filter((g) => (this.hideEmpty ? g.items.length > 0 : true));
        case 'author':
          return this.authorGroups().filter((g) => (this.hideEmpty ? g.items.length > 0 : true));
        default:
          return [];
      }
    },
    items() {
      return this.pools.workItems;
    },
    itemIds() {
      return Object.values(this.items).map((i) => i.id);
    },
  },
  methods: {
    labelGroups() {
      const groups = Object.values(this.pools.labels).map((label) => {
        return {
          title: label.title,
          items: label.workItems,
        };
      });
      const labelledItemIds = Object.values(this.pools.labels).flatMap((label) => label.workItems);
      const noLabel = subtractArrays(this.itemIds, labelledItemIds);
      return [{ title: __('No label'), items: noLabel }, ...groups];
    },
    assigneeGroups() {
      const groups = Object.values(this.pools.users).map((user) => {
        return {
          title: user.name,
          items: user.assigned,
        };
      });
      const assignedItemIds = Object.values(this.pools.users).flatMap((user) => user.assigned);
      const noAssignee = subtractArrays(this.itemIds, assignedItemIds);
      return [{ title: __('Unassigned'), items: noAssignee }, ...groups];
    },
    authorGroups() {
      const groups = Object.values(this.pools.users).map((user) => {
        return {
          title: user.name,
          items: user.authored,
        };
      });
      const authoredItemIds = Object.values(this.pools.users).flatMap((user) => user.authored);
      const noAssignee = subtractArrays(this.itemIds, authoredItemIds);
      return [{ title: __('No Author'), items: noAssignee }, ...groups];
    },
  },
};
</script>

<template>
  <div class="gl-mt-4">
    <div class="gl-ml-4 gl-flex gl-gap-x-4">
      <div>
        <label for="group-by">{{ __('Group by') }} </label>
        <select id="group-by" v-model="groupBy" name="group-by">
          <option value="label">{{ __('Label') }}</option>
          <option value="assignee">{{ __('Assignee') }}</option>
          <option value="author">{{ __('Author') }}</option>
        </select>
      </div>
      <button @click="hideEmpty = !hideEmpty">
        {{ hideEmpty ? __('Show empty') : __('Hide empty') }}
      </button>
    </div>
    <div class="gl-flex gl-w-full gl-flex-nowrap gl-overflow-x-scroll">
      <div v-for="(group, index) in groups" :key="index" class="gl-mx-4 gl-w-1/5">
        <p>{{ group.title }}</p>
        <ul class="gl-list-none gl-p-0">
          <li v-if="group.items.length === 0" class="p-2 gl-rounded gl-bg-strong gl-p-0">
            {{ __('No items') }}
          </li>
          <li v-for="id in group.items" :key="id" class="p-2 gl-rounded my-2 gl-bg-strong gl-p-0">
            <a :href="items[id].webUrl">{{ items[id].reference }}</a>
            <p>{{ items[id].title }}</p>
          </li>
        </ul>
      </div>
    </div>
  </div>
</template>
