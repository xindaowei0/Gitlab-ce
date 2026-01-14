<script>
export default {
  name: 'DashboardsList',
};
</script>

<template>
  <div>
    <p>{{ __('Dashboards List') }}</p>
    <router-link to="/test_dashboard">{{ __('Test Dashboard') }}</router-link>
  </div>
</template>
