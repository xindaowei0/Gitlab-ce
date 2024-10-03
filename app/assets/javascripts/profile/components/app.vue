<script>
import { s__ } from '~/locale';
import { USER_PROFILE_ROUTE_NAME_OVERVIEW } from '../constants';

export default {
  inject: ['followeesCount', 'followersCount'],
  computed: {
    navItems() {
      return [
        this.buildNavItem({
          name: USER_PROFILE_ROUTE_NAME_OVERVIEW,
          title: s__('UserProfile|Overview'),
          icon: 'overview',
        }),
      ];
    },
  },
  methods: {
    buildNavItem({ name, ...attributes }) {
      return {
        id: name,
        to: { name, params: { user: this.$route.params.user } },
        ...attributes,
      };
    },
  },
};
</script>

<template>
  <div class="gl-mt-5">
    <router-view />
  </div>
</template>
