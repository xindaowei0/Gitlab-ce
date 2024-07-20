import { identity } from 'lodash';
import Vue from 'vue';
// eslint-disable-next-line no-restricted-imports
import { mapActions } from 'vuex';
import { DEFAULT_BRANCH, IDE_ELEMENT_ID } from '~/ide/constants';
import PerformancePlugin from '~/performance/vue_performance_plugin';
import Translate from '~/vue_shared/translate';
import { parseBoolean } from '../lib/utils/common_utils';
import { resetServiceWorkersPublicPath } from '../lib/utils/webpack';
import ide from './components/ide.vue';
import { createRouter } from './ide_router';
import { DEFAULT_THEME } from './lib/themes';
import { createStore } from './stores';
import { OAuthCallbackDomainMismatchErrorApp } from './oauth_callback_domain_mismatch_error';
import { initLegacyWebIDE } from './legacyWebIDE';

Vue.use(Translate);

Vue.use(PerformancePlugin, {
  components: ['FileTree'],
});

/**
 * Function that receives the default store and returns an extended one.
 * @callback extendStoreCallback
 * @param {Vuex.Store} store
 * @param {Element} el
 */

/**
 * Initialize the IDE on the given element.
 *
 * @param {Element} el - The element that will contain the IDE.
 * @param {Object} options - Extra options for the IDE (Used by EE).
 * @param {Component} options.rootComponent -
 *   Component that overrides the root component.
 * @param {extendStoreCallback} options.extendStore -
 *   Function that receives the default store and returns an extended one.
 */
if (useNewWebIde) {
  const { initGitlabWebIDE } = await import('./init_gitlab_web_ide');
  initGitlabWebIDE(ideElement);
} else {
  resetServiceWorkersPublicPath();
  const { initLegacyWebIDE } = await import('./init_legacy_web_ide');
  initLegacyWebIDE(ideElement, options);
}
/**
 * Start the IDE.
 *
 * @param {Objects} options - Extra options for the IDE (Used by EE).
 */
export async function startIde(options) {
  const ideElement = document.getElementById(IDE_ELEMENT_ID);

  if (!ideElement) {
    return;
  }

  const oAuthCallbackDomainMismatchApp = new OAuthCallbackDomainMismatchErrorApp(
    ideElement,
    ideElement.dataset.callbackUrls,
  );

  if (oAuthCallbackDomainMismatchApp.isVisitingFromNonRegisteredOrigin()) {
    oAuthCallbackDomainMismatchApp.renderError();
    return;
  }

  const useNewWebIde = parseBoolean(ideElement.dataset.useNewWebIde);

  if (useNewWebIde) {
    const { initGitlabWebIDE } = await import('./init_gitlab_web_ide');
    initGitlabWebIDE(ideElement);
  } else {
    resetServiceWorkersPublicPath();
    initLegacyWebIDE(ideElement, options);
  }
}
