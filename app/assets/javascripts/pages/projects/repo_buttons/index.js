import { GlToast } from '@gitlab/ui';
import Vue from 'vue';
import VueApollo from 'vue-apollo';
import createDefaultClient from '~/lib/graphql';

import { parseBoolean } from '~/lib/utils/common_utils';
import RepoButtons from './components/repo_buttons.vue';

Vue.use(GlToast);
Vue.use(VueApollo);

const apolloProvider = new VueApollo({
  defaultClient: createDefaultClient(),
});

const initProjectRepoButtons = () => {
  const container = document.getElementById('js-project-repo-buttons');

  if (container === null) {
    return null;
  }

  const {
    canReadProject,
    isGroup,
    projectId,
    leaveConfirmMessage,
    leavePath,
    requestAccessPath,
    withdrawConfirmMessage,
    withdrawPath,

    canCreateFork,
    canForkProject,
    canReadCode,
    forksCount,
    isProjectEmpty,
    newForkUrl,
    projectForksUrl,
    projectFullPath,
    userForkUrl,

    signInPath,
    starCount,
    starred,
    starrersPath,

    emailsDisabled,
    notificationDropdownItems,
    notificationHelpPagePath,
    notificationLevel,
  } = container.dataset;

  return new Vue({
    apolloProvider,
    el: container,
    name: 'ProjectRepoButtonsRoot',
    provide: {
      canReadProject: parseBoolean(canReadProject),
      isGroup: parseBoolean(isGroup),
      leaveConfirmMessage,
      leavePath,
      objectId: projectId,
      projectId,
      requestAccessPath,
      withdrawConfirmMessage,
      withdrawPath,

      canCreateFork: parseBoolean(canCreateFork),
      canForkProject: parseBoolean(canForkProject),
      canReadCode: parseBoolean(canReadCode),
      forksCount: parseInt(forksCount, 10) || 0,
      isProjectEmpty: parseBoolean(isProjectEmpty),
      newForkUrl,
      projectForksUrl,
      projectFullPath,
      userForkUrl,

      signInPath,
      starCount: parseInt(starCount, 10) || 0,
      starred: parseBoolean(starred),
      starrersPath,

      disabled: parseBoolean(emailsDisabled),
      dropdownItems: JSON.parse(notificationDropdownItems || null),
      helpPagePath: notificationHelpPagePath,
      noFlip: true,
      initialNotificationLevel: notificationLevel,
    },
    render: (createElement) => createElement(RepoButtons),
  });
};

export { initProjectRepoButtons };
