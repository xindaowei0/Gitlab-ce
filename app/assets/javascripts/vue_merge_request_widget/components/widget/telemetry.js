import api from '~/api';
import createEventHub from '~/helpers/event_hub_factory';
import { InternalEvents } from '~/tracking';

import {
  VIEW_MERGE_REQUEST_WIDGET,
  EXPAND_MERGE_REQUEST_WIDGET,
  TELEMETRY_WIDGET_FULL_REPORT_CLICKED,
} from '../../constants';

function simplifyWidgetName(componentName) {
  const noWidget = componentName.replace(/^Widget/, '');
  const camelName = noWidget.charAt(0).toLowerCase() + noWidget.slice(1);
  const tierlessName = camelName.replace(/(CE|EE)$/, '');

  return tierlessName;
}

function baseWidgetName(extensionName) {
  return extensionName.replace(/([A-Z])/g, '_$1').toLowerCase();
}

function baseRedisEventName(extensionName) {
  const redisEventName = extensionName.replace(/([A-Z])/g, '_$1').toLowerCase();

  return `i_code_review_merge_request_widget_${redisEventName}`;
}

function whenable(bus) {
  return function when(event) {
    return ({ execute, track, special }) => {
      bus.$on(event, (busEvent) => {
        track.forEach((redisEvent) => {
          execute(redisEvent);
        });

        special?.({ event, execute, track, bus, busEvent });
      });
    };
  };
}

function defaultBehaviorEvents({ bus, config }) {
  const when = whenable(bus);
  const fullReportIsClicked = when(TELEMETRY_WIDGET_FULL_REPORT_CLICKED);
  const toHll = config?.uniqueUser || {};
  const toCounts = config?.counter || {};
  const user = api.trackRedisHllUserEvent.bind(api);
  const count = api.trackRedisCounterEvent.bind(api);

  if (toHll.clickFullReport) {
    fullReportIsClicked({ execute: user, track: toHll.clickFullReport });
  }
  if (toCounts.clickFullReport) {
    fullReportIsClicked({ execute: count, track: toCounts.clickFullReport });
  }
}

function baseTelemetry(componentName) {
  const simpleExtensionName = simplifyWidgetName(componentName);
  /*
   * Telemetry config format is:
   *    {
   *        TELEMETRY_TYPE: {
   *            BEHAVIOR: [ EVENT_NAME, ... ]
   *        }
   *    }
   *
   * Right now, there are currently configurations for these telemetry types:
   *     - uniqueUser is sent to RedisHLL
   *     - counter is sent to a regular Redis counter
   */
  return {
    uniqueUser: {
      clickFullReport: [`${baseRedisEventName(simpleExtensionName)}_click_full_report`],
    },
    counter: {
      clickFullReport: [`${baseRedisEventName(simpleExtensionName)}_count_click_full_report`],
    },
  };
}

export function createTelemetryHub(componentName) {
  const bus = createEventHub();
  const config = baseTelemetry(componentName);

  defaultBehaviorEvents({ bus, config });

  return {
    viewed() {
      InternalEvents.trackEvent(VIEW_MERGE_REQUEST_WIDGET, {
        label: baseWidgetName(simplifyWidgetName(componentName)),
      });
    },
    expanded({ type }) {
      InternalEvents.trackEvent(EXPAND_MERGE_REQUEST_WIDGET, {
        label: baseWidgetName(simplifyWidgetName(componentName)),
      });

      InternalEvents.trackEvent(EXPAND_MERGE_REQUEST_WIDGET, {
        label: baseWidgetName(simplifyWidgetName(componentName)),
        property: type,
      });
    },
    fullReportClicked() {
      bus.$emit(TELEMETRY_WIDGET_FULL_REPORT_CLICKED);
    },
    /* I want a Record here: #{ ...config } // and then the comment would be: This is for debugging only, changing your reference to it does nothing. 😘 */
    config: Object.freeze({ ...config }), // This is *intended* to be for debugging only, but it's pretty mutable, and it has references to live data in child props
    bus,
  };
}
