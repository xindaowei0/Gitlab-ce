import { GlTabsBehavior, HISTORY_TYPE_HASH } from '~/tabs';

export default class EmptyProject {
  constructor() {
    this.configureGitTabsEl = document.querySelector('.js-configure-git-tabs');
    this.loadedConfigureGitTabs = new WeakSet();

    this.emptyProjectTabsEl = document.querySelector('.js-empty-project-tabs');
    this.loadedEmptyProjectTabsEl = new WeakSet();

    // eslint-disable-next-line no-new
    new GlTabsBehavior(this.configureGitTabsEl, { history: HISTORY_TYPE_HASH });
    // eslint-disable-next-line no-new
    new GlTabsBehavior(this.emptyProjectTabsEl, { history: HISTORY_TYPE_HASH });
  }
}
