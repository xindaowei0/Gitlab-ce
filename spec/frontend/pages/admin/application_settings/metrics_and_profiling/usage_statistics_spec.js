import {
  setHelperText,
  checkOptionalMetrics,
} from '~/pages/admin/application_settings/metrics_and_profiling/usage_statistics';
import * as constants from '~/pages/admin/application_settings/metrics_and_profiling/constants';

describe('Optional Metrics Tests', () => {
  beforeEach(() => {
    document.body.innerHTML = `
      <div id="service_ping_features_helper_text"></div>
      <label id="service_ping_features_label" class=""></label>
      <input type="checkbox" id="application_setting_usage_ping_features_enabled" />
      <input type="checkbox" id="application_setting_usage_ping_enabled" />
      <input type="checkbox" id="application_setting_include_optional_metrics_in_service_ping" />
    `;
  });

  describe('setHelperText Functionality', () => {
    it('should enable helper text when optional metrics are enabled', () => {
      const optionalMetricsServicePingCheckbox = document.getElementById(
        'application_setting_include_optional_metrics_in_service_ping',
      );
      optionalMetricsServicePingCheckbox.checked = true;
      setHelperText(optionalMetricsServicePingCheckbox);

      const helperText = document.getElementById('service_ping_features_helper_text').textContent;
      expect(helperText).toEqual(constants.HELPER_TEXT_OPTIONAL_METRICS_ENABLED);
    });

    it('should disable helper text when optional metrics are disabled', () => {
      const optionalMetricsServicePingCheckbox = document.getElementById(
        'application_setting_include_optional_metrics_in_service_ping',
      );
      optionalMetricsServicePingCheckbox.checked = false;
      setHelperText(optionalMetricsServicePingCheckbox);

      const helperText = document.getElementById('service_ping_features_helper_text').textContent;
      expect(helperText).toEqual(constants.HELPER_TEXT_OPTIONAL_METRICS_DISABLED);
    });
  });

  describe('checkOptionalMetrics Functionality', () => {
    it('should disable optional metrics when service ping is disabled', () => {
      const servicePingCheckbox = document.getElementById('application_setting_usage_ping_enabled');
      servicePingCheckbox.checked = false;
      checkOptionalMetrics(servicePingCheckbox);

      const optionalMetricsCheckbox = document.getElementById(
        'application_setting_include_optional_metrics_in_service_ping',
      );
      expect(optionalMetricsCheckbox.disabled).toBe(true);
      expect(optionalMetricsCheckbox.checked).toBe(false);
    });
  });
});
