import Tracking from '~/tracking';
import { validateEvent } from './tracking_internal_events_helper';

let document;
let handlers;

export function mockTracking(category = '_category_', documentOverride, spyMethod) {
  document = documentOverride || window.document;
  window.snowplow = () => {};
  handlers = Tracking.bindDocument(category, document);
  return spyMethod
    ? spyMethod(Tracking, 'event').mockImplementation(async (c, eventName, properties = {}) => {
        const { label, property, value, extra } = properties;

        const validProperties = {};
        if (label !== undefined) validProperties.label = label;
        if (property !== undefined) validProperties.property = property;
        if (value !== undefined) validProperties.value = value;
        if (extra !== undefined) Object.assign(validProperties, extra);

        await validateEvent(eventName, validProperties);
      })
    : null;
}

export function unmockTracking() {
  window.snowplow = undefined;
  handlers.forEach((event) => document.removeEventListener(event.name, event.func));
  document = null;
}

export function triggerEvent(selectorOrEl, eventName = 'click') {
  const event = new Event(eventName, { bubbles: true });
  const el = typeof selectorOrEl === 'string' ? document.querySelector(selectorOrEl) : selectorOrEl;

  el.dispatchEvent(event);
}
