import Vue from 'vue';
import OAuthDomainMismatchError from './components/oauth_domain_mismatch_error.vue';
import { parseCallbackUrls } from './lib/parse_callback_urls';

export class OAuthCallbackDomainMismatchErrorApp {
  #el;
  #callbackUrls;

  constructor(el) {
    this.#el = el;
    this.#callbackUrls = parseCallbackUrls(el.dataset.callbackUrls);
  }

  isVisitingFromNonRegisteredOrigin() {
    return (
      this.#callbackUrls.length &&
      !this.#callbackUrls.some((x) => x.origin === window.location.origin)
    );
  }

  renderError() {
    const callbackUrls = this.#callbackUrls;
    const el = this.#el;

    if (!el) return null;

    return new Vue({
      el,
      render(createElement) {
        return createElement(OAuthDomainMismatchError, {
          props: {
            callbackUrls,
          },
        });
      },
    });
  }
}
