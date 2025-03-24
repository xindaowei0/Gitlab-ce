import Vue from 'vue';
import VueRouter from 'vue-router';
import { parseBoolean } from '~/lib/utils/common_utils';
import ProjectRunnerSettings from './project_runner_settings_app.vue';

Vue.use(VueRouter);

export const initProjectRunnerSettings = (selector = '#js-vue-project-runner-settings') => {
  const el = document.querySelector(selector);

  if (!el) {
    return null;
  }

  const {
    canCreateRunner,
    allowRegistrationToken,
    registrationToken,
    projectId,
    projectRunners,
    newProjectRunnerPath,
    assignableRunners,
    groupRunners,
    instanceRunners,
    instanceRunnersCount,
    runnerBelongsToOneProject,
    projectRunnerProjectPath,
  } = el.dataset;

  return new Vue({
    el,
    provide: {
      canCreateRunner: parseBoolean(canCreateRunner),
      allowRegistrationToken: parseBoolean(allowRegistrationToken),
      registrationToken,
      projectId,
      newProjectRunnerPath,
      projectRunners: JSON.parse(projectRunners),
      assignableRunners: JSON.parse(assignableRunners),
      groupRunners: JSON.parse(groupRunners),
      instanceRunners: JSON.parse(instanceRunners),
      instanceRunnersCount,
      runnerBelongsToOneProject: parseBoolean(runnerBelongsToOneProject),
      projectRunnerProjectPath,
    },
    render(h) {
      return h(ProjectRunnerSettings, {});
    },
  });
};
