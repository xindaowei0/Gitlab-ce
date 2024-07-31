<!-- eslint-disable vue/multi-word-component-names -->
<script>
import ListItem from './list_item.vue';

export default {
  components: {
    ListItem,
  },
  props: {
    savedReplies: {
      type: Array,
      required: true,
    },
  },
};
</script>

<template>
  <div>
    <ul class="content-list">
      <list-item v-for="template in savedReplies" :key="template.id" :template="template" />
    </ul>
  </div>
</template>
