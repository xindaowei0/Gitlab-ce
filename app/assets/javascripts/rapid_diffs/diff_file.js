import { VIEWER_ADAPTERS } from './adapters';
// required for easier mocking in tests
import IntersectionObserver from './intersection_observer';
import { eventBus } from './event_bus';

/** @module RapidDiffs */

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
  /** @type {diffElement} */
  diffElement;
  /** @type {viewer} */
  viewer;
  // used by adapters to store intermediate state
  sink = {};

  adapterConfig = VIEWER_ADAPTERS;

  mount() {
    const [diffElement] = this.children;
    this.diffElement = diffElement;
    this.viewer = this.dataset.viewer;
    sharedObserver.observe(this);
    this.boundOnClick = this.onClick.bind(this);
    eventBus.$onAll(this.onCustomEvent.bind(this));
    this.triggerAdapterHook('onMount');
  }

  triggerAdapterHook(hookName, ...args) {
    this.adapters.forEach((adapter) => adapter[hookName]?.call?.(this.adapterContext, ...args));
  }

  onVisible() {
    this.diffElement.addEventListener('click', this.boundOnClick);
    this.triggerAdapterHook('onVisible');
  }

  onInvisible() {
    this.triggerAdapterHook('onInvisible');
    this.diffElement.removeEventListener('click', this.boundOnClick);
  }

  onClick(event) {
    if (!event.target) return;
    this.triggerAdapterHook('onClick', event);
  }

  onCustomEvent(event, ...args) {
    this.adapters.forEach((adapter) =>
      adapter.customEvents?.[event]?.call?.(this.adapterContext, ...args),
    );
  }

  get serverData() {
    return { ...this.dataset };
  }

  /** @returns {adapterContext} */
  get adapterContext() {
    return {
      diffElement: this.diffElement,
      viewer: this.viewer,
      sink: this.sink,
      serverData: this.serverData,
    };
  }

  /** @returns {diffFileAdapter[]} */
  get adapters() {
    return this.adapterConfig[this.viewer];
  }
}
