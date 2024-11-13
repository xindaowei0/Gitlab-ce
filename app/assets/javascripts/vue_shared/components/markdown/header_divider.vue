<script>
import recordMockProps from '../../record_mock_props';

export default {
  name: 'HeaderDivider',
  mounted() {
    recordMockProps(this);
  },
};
</script>
<template>
  <div class="gl-flex gl-py-2">
    <div class="gl-border-l gl-ml-2 gl-pl-3"></div>
  </div>
</template>
