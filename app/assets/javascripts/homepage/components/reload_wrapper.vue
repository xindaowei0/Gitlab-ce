<script>
export default {
  name: 'ReloadWrapper',
  props: {
    onReload: {
      type: Function,
      required: true,
    },
  },
  mounted() {
    document.addEventListener('visibilitychange', this.handleVisibilityChanged);
  },
  beforeDestroy() {
    document.removeEventListener('visibilitychange', this.handleVisibilityChanged);
  },
  methods: {
    handleVisibilityChanged() {
      if (!document.hidden) {
        this.onReload();
      }
    },
  },
};
</script>

<template>
  <div>
    <slot></slot>
  </div>
</template>
