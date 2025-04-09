<script>
import { s__ } from '~/locale';

export default {
  name: 'GroupImportHistory',
  props: {
    groupName: {
      type: String,
      required: true,
    },
  },
  computed: {
    importHistoryText() {
      return s__('GroupImport|Import history');
    },
  },
};
</script>

<template>
  <div>
    <h1 class="page-title">{{ groupName }} {{ importHistoryText }}</h1>
  </div>
</template>
