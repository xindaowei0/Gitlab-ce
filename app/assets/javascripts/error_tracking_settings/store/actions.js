import axios from '~/lib/utils/axios_utils';
import types from './mutation_types';
import createFlash from '~/flash';
import { __ } from '~/locale';
import { transformBackendProject, transformFrontendProject } from '../utils';

// TODO: determine action naming conventions
export default {
  fetchProjects({ dispatch, state }, data) {
    dispatch('requestProjects');
    return axios
      .post(`${data.listProjectsEndpoint}.json`, {
        error_tracking_setting: {
          api_host: state.apiHost,
          token: state.token,
        },
      })
      .then(res => {
        dispatch('receiveProjectsSuccess', res.data.projects.map(transformBackendProject));
      })
      .catch(() => {
        dispatch('receiveProjectsError');
      });
  },
  requestProjects({ commit }) {
    commit(types.RESET_CONNECT);
  },
  receiveProjectsSuccess({ commit }, projects) {
    commit(types.UPDATE_CONNECT_SUCCESS);
    commit(types.RECEIVE_PROJECTS, projects);
  },
  receiveProjectsError({ commit }) {
    commit(types.UPDATE_CONNECT_ERROR);
    commit(types.RECEIVE_PROJECTS, null);
  },
  updateSettings({ dispatch, state }, data) {
    dispatch('requestSettings');
    return axios
      .patch(data.operationsSettingsEndpoint, {
        project: {
          error_tracking_setting_attributes: {
            api_host: state.apiHost,
            enabled: state.enabled,
            token: state.token,
            project: state.selectedProject ? transformFrontendProject(state.selectedProject) : null,
          },
        },
      })
      .then(() => {
        dispatch('receiveSettingsSuccess');
      })
      .catch(err => {
        dispatch('receiveSettingsError', err);
      });
  },
  requestSettings({ commit }) {
    commit(types.UPDATE_SETTINGS_LOADING, true);
  },
  receiveSettingsSuccess({ commit }) {
    createFlash(__('Your changes have been saved.'), 'notice');
    commit(types.UPDATE_SETTINGS_LOADING, false);
  },
  receiveSettingsError({ commit }, err) {
    createFlash(
      `${__('There was an error saving your changes.')} ${err.message ? err.message : ''}`,
      'alert',
    );
    commit(types.UPDATE_SETTINGS_LOADING, false);
  },
  updateApiHost({ commit }, apiHost) {
    commit(types.UPDATE_API_HOST, apiHost);
    commit(types.RESET_CONNECT);
  },
  updateEnabled({ commit }, enabled) {
    commit(types.UPDATE_ENABLED, enabled);
  },
  updateToken({ commit }, token) {
    commit(types.UPDATE_TOKEN, token);
    commit(types.RESET_CONNECT);
  },
  updateSelectedProject({ commit }, selectedProject) {
    commit(types.UPDATE_SELECTED_PROJECT, selectedProject);
  },
};
