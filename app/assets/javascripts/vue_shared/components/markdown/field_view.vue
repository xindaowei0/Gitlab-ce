<script>
import recordMockProps from '../../record_mock_props';

import { renderGFM } from '~/behaviors/markdown/render_gfm';

export default {
  name: 'FieldView',

  props: {
    isLoading: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  watch: {
    isLoading() {
      this.handleGFM();
    },
  },
  mounted() {
    recordMockProps(this);

    this.handleGFM();
  },
  methods: {
    handleGFM() {
      if (this.isLoading) return;
      renderGFM(this.$el);
    },
  },
};
</script>

<template>
  <div><slot></slot></div>
</template>
