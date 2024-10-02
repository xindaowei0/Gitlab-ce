import Vue from 'vue';
import VueApollo from 'vue-apollo';
import VueRouter from 'vue-router';

import createDefaultClient from '~/lib/graphql';

import ProfileApp from './components/app.vue';
import RouterViewOverview from './components/router_views/router_view_overview.vue';
import RouterViewActivity from './components/router_views/router_view_activity.vue';
import RouterViewGroups from './components/router_views/router_view_groups.vue';
import RouterViewContributedProjects from './components/router_views/router_view_contributed_projects.vue';
import RouterViewPersonalProjects from './components/router_views/router_view_personal_projects.vue';
import RouterViewStarredProjects from './components/router_views/router_view_starred_projects.vue';
import RouterViewSnippets from './components/router_views/router_view_snippets.vue';
import RouterViewFollowers from './components/router_views/router_view_followers.vue';
import RouterViewFollowing from './components/router_views/router_view_following.vue';
import {
  USER_PROFILE_ROUTE_NAME_OVERVIEW,
  USER_PROFILE_ROUTE_NAME_ACTIVITY,
  USER_PROFILE_ROUTE_NAME_GROUPS,
  USER_PROFILE_ROUTE_NAME_CONTRIBUTED_PROJECTS,
  USER_PROFILE_ROUTE_NAME_PERSONAL_PROJECTS,
  USER_PROFILE_ROUTE_NAME_STARRED_PROJECTS,
  USER_PROFILE_ROUTE_NAME_SNIPPETS,
  USER_PROFILE_ROUTE_NAME_FOLLOWERS,
  USER_PROFILE_ROUTE_NAME_FOLLOWING,
} from './constants';

import UserAchievements from './components/user_achievements.vue';

Vue.use(VueApollo);

export const createRouter = () => {
  const routes = [
    {
      name: USER_PROFILE_ROUTE_NAME_ACTIVITY,
      path: '/users/:user*/activity',
      component: RouterViewActivity,
    },
    {
      name: USER_PROFILE_ROUTE_NAME_GROUPS,
      path: '/users/:user*/groups',
      component: RouterViewGroups,
    },
    {
      name: USER_PROFILE_ROUTE_NAME_CONTRIBUTED_PROJECTS,
      path: '/users/:user*/contributed',
      component: RouterViewContributedProjects,
    },
    {
      name: USER_PROFILE_ROUTE_NAME_PERSONAL_PROJECTS,
      path: '/users/:user*/projects',
      component: RouterViewPersonalProjects,
    },
    {
      name: USER_PROFILE_ROUTE_NAME_STARRED_PROJECTS,
      path: '/users/:user*/starred',
      component: RouterViewStarredProjects,
    },
    {
      name: USER_PROFILE_ROUTE_NAME_SNIPPETS,
      path: '/users/:user*/snippets',
      component: RouterViewSnippets,
    },
    {
      name: USER_PROFILE_ROUTE_NAME_FOLLOWERS,
      path: '/users/:user*/followers',
      component: RouterViewFollowers,
    },
    {
      name: USER_PROFILE_ROUTE_NAME_FOLLOWING,
      path: '/users/:user*/following',
      component: RouterViewFollowing,
    },
    { name: USER_PROFILE_ROUTE_NAME_OVERVIEW, path: '/:user*', component: RouterViewOverview },
  ];

  return new VueRouter({
    routes,
    mode: 'history',
    base: '/',
    scrollBehavior(to, from, savedPosition) {
      return savedPosition || { x: 0, y: 0 };
    },
  });
};

export const initUserProfileApp = () => {
  Vue.use(VueRouter);

  const el = document.getElementById('js-user-profile-app');

  if (!el) return false;

  const {
    followeesCount,
    followersCount,
    userCalendarPath,
    userActivityPath,
    utcOffset,
    userId,
    snippetsEmptyState,
    newSnippetPath,
    followEmptyState,
  } = el.dataset;

  const apolloProvider = new VueApollo({
    defaultClient: createDefaultClient(),
  });

  return new Vue({
    el,
    apolloProvider,
    name: 'ProfileRoot',
    router: createRouter(),
    provide: {
      followeesCount: parseInt(followeesCount, 10),
      followersCount: parseInt(followersCount, 10),
      userCalendarPath,
      userActivityPath,
      utcOffset,
      userId,
      snippetsEmptyState,
      newSnippetPath,
      followEmptyState,
    },
    render(createElement) {
      return createElement(ProfileApp);
    },
  });
};

export const initUserAchievements = () => {
  const el = document.getElementById('js-user-achievements');

  if (!el) return false;

  const { rootUrl, userId } = el.dataset;

  const apolloProvider = new VueApollo({
    defaultClient: createDefaultClient(),
  });

  return new Vue({
    el,
    apolloProvider,
    name: 'UserAchievements',
    provide: { rootUrl, userId: parseInt(userId, 10) },
    render(createElement) {
      return createElement(UserAchievements);
    },
  });
};
