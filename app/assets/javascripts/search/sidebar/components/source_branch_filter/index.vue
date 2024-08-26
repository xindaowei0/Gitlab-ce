<script>
import BranchSelector from '~/search/sidebar/components/shared/ref_dropdown.vue';
import { statusFilterData } from './data';

export default {
  name: 'SourceBranchFilter',
  components: {
    BranchSelector,
  },
  statusFilterData,
};
</script>

<template>
  <branch-selector />
</template>
