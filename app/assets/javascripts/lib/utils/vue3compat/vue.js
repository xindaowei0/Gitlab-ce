import VueCompatOriginal from '@vue/compat';
import { compatConfig } from './compat_config';

export * from '@vue/compat';

class GitLabPatchedVue extends VueCompatOriginal {
  constructor(rawConfig, ...rest) {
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

GitLabPatchedVue.configureCompat(compatConfig);

export default GitLabPatchedVue;
