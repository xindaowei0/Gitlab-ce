/** @typedef {import('./app/index.js').RapidDiffsFacade} */
import { DIFF_FILE_MOUNTED } from './dom_events';
// required for easier mocking in tests
import IntersectionObserver from './intersection_observer';
import * as events from './events';

const eventNames = Object.values(events);

const sharedObserver = new IntersectionObserver((entries) => {
  entries.forEach((entry) => {
    if (entry.isIntersecting) {
      entry.target.onVisible();
    } else {
      entry.target.onInvisible();
    }
  });
});

export class DiffFile extends HTMLElement {
  /** @param {RapidDiffsFacade} app */
  app;
  diffElement;
  viewer;
  // intermediate state storage for adapters
  sink = {};

  static findByFileHash(hash) {
    return document.querySelector(`diff-file[id="${hash}"]`);
  }

  static getAll() {
    return Array.from(document.querySelectorAll('diff-file'));
  }

  mount(app) {
    this.app = app;
    const [diffElement] = this.children;
    this.diffElement = diffElement;
    this.viewer = this.dataset.viewer;
    this.observeVisibility();
    this.diffElement.addEventListener('click', this.onClick.bind(this));
    this.trigger(events.MOUNTED);
    this.dispatchEvent(new CustomEvent(DIFF_FILE_MOUNTED, { bubbles: true }));
  }

  trigger(event, ...args) {
    if (!eventNames.includes(event))
      throw new Error(
        `Missing event declaration: ${event}. Did you forget to declare this in ~/rapid_diffs/events.js?`,
      );
    this.adapters.forEach((adapter) => adapter[event]?.call?.(this.adapterContext, ...args));
  }

  observeVisibility() {
    if (!this.adapters.some((adapter) => adapter[events.VISIBLE] || adapter[events.INVISIBLE]))
      return;
    sharedObserver.observe(this);
  }

  onVisible() {
    this.trigger(events.VISIBLE);
  }

  onInvisible() {
    this.trigger(events.INVISIBLE);
  }

  onClick(event) {
    const clickActionElement = event.target.closest('[data-click]');
    if (clickActionElement) {
      const clickAction = clickActionElement.dataset.click;
      this.adapters.forEach((adapter) =>
        adapter.clicks?.[clickAction]?.call?.(this.adapterContext, event, clickActionElement),
      );
    }
    this.trigger(events.CLICK, event);
  }

  selectFile() {
    this.scrollIntoView();
    // TODO: add outline for active file
  }

  get data() {
    const data = { ...this.dataset };
    // viewer is dynamic, should be accessed via this.viewer
    delete data.viewer;
    return data;
  }

  get adapterContext() {
    return {
      app: this.app,
      diffElement: this.diffElement,
      viewer: this.viewer,
      sink: this.sink,
      data: this.data,
      trigger: this.trigger.bind(this),
      replaceWith: this.replaceWith.bind(this),
    };
  }

  get adapters() {
    return this.app.adapterConfig[this.viewer] || [];
  }
}
