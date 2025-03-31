import Vue from 'vue';
import VueApollo from 'vue-apollo';
import createDefaultClient from '~/lib/graphql';
import { parseBoolean } from '~/lib/utils/common_utils';
import { createLocalState } from '../graphql/list/local_state';
import ProjectRunnersSettingsApp from './project_runners_settings_app.vue';

Vue.use(VueApollo);

export const initProjectRunnersSettings = (selector = '#js-project-runners-settings') => {
  const el = document.querySelector(selector);

  if (!el) {
    return null;
  }

  const { cacheConfig, typeDefs, localMutations } = createLocalState();

  const apolloProvider = new VueApollo({
    defaultClient: createDefaultClient({}, { cacheConfig, typeDefs }),
  });

  const {
    canCreateRunner,
    canCreateRunnerGroup,
    canRegisterRunnerGroup,
    allowRegistrationToken,
    registrationToken,
    newProjectRunnerPath,
    projectRunnersActions,
    groupFullPath,
    // Group runner toggle
    projectGroup,
    groupRunnersEnabled,
    groupRunnersPath,
    toggleGroupRunnersProjectRunnersPath,
    // Shared runner toggle
    isDisabledAndUnoverridable,
    isEnabled,
    updatePath,
    identityVerificationPath,
    groupName,
    groupSettingsPath,
  } = el.dataset;

  return new Vue({
    el,
    apolloProvider,
    provide: {
      canCreateRunner: parseBoolean(canCreateRunner),
      canCreateRunnerGroup: parseBoolean(canCreateRunnerGroup),
      canRegisterRunnerGroup: parseBoolean(canRegisterRunnerGroup),
      allowRegistrationToken: parseBoolean(allowRegistrationToken),
      registrationToken,
      groupRunnersEnabled: parseBoolean(groupRunnersEnabled),
      newProjectRunnerPath,
      toggleGroupRunnersProjectRunnersPath,
      groupFullPath,
      projectGroup,
      groupRunnersPath,
      projectRunnersActions: JSON.parse(projectRunnersActions),
      localMutations,
      identityVerificationPath,

      // Normally this will have a value from a helper. We set it to true here
      // because the alert that uses the value is only rendered if a specific
      // error is returned from the backend after the update project settings
      // XHR request completes
      identityVerificationRequired: true,
      isDisabledAndUnoverridable: parseBoolean(isDisabledAndUnoverridable),
      isEnabled: parseBoolean(isEnabled),
      updatePath,
      groupName,
      groupSettingsPath,
    },
    render(h) {
      return h(ProjectRunnersSettingsApp, {});
    },
  });
};
