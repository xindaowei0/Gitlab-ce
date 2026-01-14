<script>
export default {
  name: 'DashboardComponent',
  computed: {
    slug() {
      return this.$route.params.slug;
    },
  },
};
</script>

<template>
  <div>
    <p>{{ `${__('Dashboard')} - ${slug}` }}</p>
  </div>
</template>
