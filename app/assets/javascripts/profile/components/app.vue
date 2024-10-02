<script>
import { s__ } from '~/locale';
import SidebarPortal from '~/super_sidebar/components/sidebar_portal.vue';
import NavItem from '~/super_sidebar/components/nav_item.vue';
import {
  USER_PROFILE_ROUTE_NAME_ACTIVITY,
  USER_PROFILE_ROUTE_NAME_CONTRIBUTED_PROJECTS,
  USER_PROFILE_ROUTE_NAME_FOLLOWERS,
  USER_PROFILE_ROUTE_NAME_FOLLOWING,
  USER_PROFILE_ROUTE_NAME_GROUPS,
  USER_PROFILE_ROUTE_NAME_OVERVIEW,
  USER_PROFILE_ROUTE_NAME_PERSONAL_PROJECTS,
  USER_PROFILE_ROUTE_NAME_SNIPPETS,
  USER_PROFILE_ROUTE_NAME_STARRED_PROJECTS,
} from '../constants';

export default {
  components: { SidebarPortal, NavItem },
  inject: ['userId', 'followeesCount', 'followersCount'],
  computed: {
    navItems() {
      return [
        this.buildNavItem({
          name: USER_PROFILE_ROUTE_NAME_OVERVIEW,
          title: s__('UserProfile|Overview'),
          icon: 'overview',
        }),
        this.buildNavItem({
          name: USER_PROFILE_ROUTE_NAME_ACTIVITY,
          title: s__('UserProfile|Activity'),
          icon: 'history',
        }),
        this.buildNavItem({
          name: USER_PROFILE_ROUTE_NAME_GROUPS,
          title: s__('UserProfile|Groups'),
          icon: 'group',
        }),
        this.buildNavItem({
          name: USER_PROFILE_ROUTE_NAME_CONTRIBUTED_PROJECTS,
          title: s__('UserProfile|Contributed projects'),
          icon: 'project',
        }),
        this.buildNavItem({
          name: USER_PROFILE_ROUTE_NAME_PERSONAL_PROJECTS,
          title: s__('UserProfile|Personal projects'),
          icon: 'project',
        }),
        this.buildNavItem({
          name: USER_PROFILE_ROUTE_NAME_STARRED_PROJECTS,
          title: s__('UserProfile|Starred projects'),
          icon: 'star-o',
        }),
        this.buildNavItem({
          name: USER_PROFILE_ROUTE_NAME_SNIPPETS,
          title: s__('UserProfile|Snippets'),
          icon: 'snippet',
        }),
        this.buildNavItem({
          name: USER_PROFILE_ROUTE_NAME_FOLLOWERS,
          title: s__('UserProfile|Followers'),
          icon: 'users',
          pill_count: this.followersCount,
        }),
        this.buildNavItem({
          name: USER_PROFILE_ROUTE_NAME_FOLLOWING,
          title: s__('UserProfile|Following'),
          icon: 'users',
          pill_count: this.followeesCount,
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
    <sidebar-portal>
      <nav class="gl-relative gl-p-2">
        <ul class="gl-list-style-none gl-p-0">
          <nav-item v-for="navItem in navItems" :key="navItem.id" :item="navItem" />
        </ul>
      </nav>
    </sidebar-portal>
    <router-view />
  </div>
</template>
