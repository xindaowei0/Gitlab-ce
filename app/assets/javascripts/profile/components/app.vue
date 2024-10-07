<script>
import { s__ } from '~/locale';
import SidebarPortal from '~/super_sidebar/components/sidebar_portal.vue';
import NavItem from '~/super_sidebar/components/nav_item.vue';
import {
  USER_PROFILE_ROUTE_NAME_ACTIVITY,
  USER_PROFILE_ROUTE_NAME_PERSONAL_PROJECTS,
  USER_PROFILE_ROUTE_NAME_FOLLOWERS,
} from '../constants';

export default {
  name: 'UserProfileApp',
  components: { SidebarPortal, NavItem },
  inject: ['followersCount'],
  computed: {
    navItems() {
      return [
        this.buildNavItem({
          name: USER_PROFILE_ROUTE_NAME_ACTIVITY,
          title: s__('UserProfile|Activity'),
          icon: 'history',
        }),
        this.buildNavItem({
          name: USER_PROFILE_ROUTE_NAME_PERSONAL_PROJECTS,
          title: s__('UserProfile|Personal projects'),
          icon: 'project',
        }),
        this.buildNavItem({
          name: USER_PROFILE_ROUTE_NAME_FOLLOWERS,
          title: s__('UserProfile|Followers'),
          icon: 'users',
          pill_count: this.followersCount,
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
  <div>
    <sidebar-portal>
      <nav class="gl-relative gl-p-2">
        <ul class="gl-list-none gl-p-0">
          <nav-item v-for="navItem in navItems" :key="navItem.id" :item="navItem" />
        </ul>
      </nav>
    </sidebar-portal>
    <router-view class="gl-pt-5" />
  </div>
</template>
