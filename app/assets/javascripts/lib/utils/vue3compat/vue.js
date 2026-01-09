import VueCompatOriginal from '@vue/compat';
import { logDevNotice } from '~/lib/logger';
import { compatConfig } from './compat_config';

export * from '@vue/compat';

class GitLabPatchedVue extends VueCompatOriginal {
  constructor(rawConfig, ...rest) {
    if (rawConfig?.name) {
      logDevNotice(`[V] Using Vue.js 3 (with @vue/compat) for ${rawConfig.name}`);
    }

    const config = rawConfig?.el ? { ...rawConfig } : rawConfig;
    let originalEl;
    if (config?.el) {
      originalEl = config.el instanceof Element ? config.el : document.querySelector(config.el);
      config.el = new DocumentFragment();
    }
    super(config, ...rest);
    if (originalEl) {
      originalEl.parentNode.replaceChild(config.el, originalEl);
    }
  }

  static use(plugin, ...options) {
    if (plugin && typeof plugin.install === 'function') {
      plugin.install(this, ...options);
    } else if (typeof plugin === 'function') {
      plugin(this, ...options);
    }

    return this;
  }
}

GitLabPatchedVue.mixin({
  created() {
    // eslint-disable-next-line no-underscore-dangle
    if (this._bv__toast) {
      // eslint-disable-next-line no-underscore-dangle
      this.$bvToast = this._bv__toast;
    }
  },
});

GitLabPatchedVue.configureCompat(compatConfig);

export default GitLabPatchedVue;
