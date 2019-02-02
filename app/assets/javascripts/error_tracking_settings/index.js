import $ from 'jquery';
import Vue from 'vue';
import store from './store';
import types from './store/mutation_types';
// TODO: move this into a utility somewhere
import { transformBackendProject } from './store/actions';
import ErrorTrackingSettings from './components/error_tracking_settings.vue';

const getInitialProject = projectDataElement => {
  const {
    project: { name, slug, organization_name, organization_slug },
  } = projectDataElement.data();
  if (slug) {
    return transformBackendProject({
      slug,
      name,
      organization_name,
      organization_slug,
    });
  }
  return null;
};

export default () => {
  const formContainerEl = $('.js-error-tracking-form').first();
  const { apiHost, enabled, token, listProjectsEndpoint } = formContainerEl.data();
  const operationsSettingsEndpoint = formContainerEl.attr('action');
  const initialProject = getInitialProject(formContainerEl);

  // Set up initial store state from DOM
  store.dispatch('updateApiHost', apiHost);
  store.dispatch('updateEnabled', enabled);
  store.dispatch('updateToken', token);
  store.dispatch('updateSelectedProject', initialProject);

  return new Vue({
    el: formContainerEl[0],
    store,
    components: {
      ErrorTrackingSettings,
    },
    render(createElement) {
      return createElement(ErrorTrackingSettings, {
        props: {
          listProjectsEndpoint,
          operationsSettingsEndpoint,
        },
      });
    },
  });
};
