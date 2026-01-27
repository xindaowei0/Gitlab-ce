<script>
import axios from '~/lib/utils/axios_utils';
import { normalizeHeaders } from '~/lib/utils/common_utils';
import Poll from '~/lib/utils/poll';
import { n__, s__, sprintf } from '~/locale';
import { EXTENSION_ICONS } from '~/vue_merge_request_widget/constants';
import { LICENSE_APPROVAL_STATUS } from 'ee/vue_shared/license_compliance/constants';
import { helpPagePath } from '~/helpers/help_page_helper';
import Report from '../components/report.vue';

const APPROVAL_STATUS_TO_ICON = {
  allowed: EXTENSION_ICONS.success,
  denied: EXTENSION_ICONS.failed,
  unclassified: EXTENSION_ICONS.notice,
};

const parseDependencies = (dependencies) => {
  return dependencies.map((dependency) => dependency.name).join(', ');
};

export default {
  name: 'LicenseCompliancePageV2',
  i18n: {
    loading: s__('ciReport|License Compliance test metrics results are being parsed'),
    error: s__('ciReport|License Compliance failed loading results'),
  },
  components: {
    Report,
  },
  props: {
    mr: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      isLoading: true,
      summaryError: null,
      contentError: null,
      licenseReport: {
        new_licenses: [],
        existing_licenses: [],
        removed_licenses: [],
      },
      collapsedData: {
        new_licenses: 0,
        existing_licenses: 0,
        removed_licenses: 0,
        approval_required: false,
        has_denied_licenses: false,
      },
      activePolls: [],
    };
  },
  computed: {
    licenseCompliancePaths() {
      return {
        collapsed: this.mr.licenseCompliance?.license_scanning_comparison_collapsed_path,
        expanded: this.mr.licenseCompliance?.license_scanning_comparison_path,
        fullReport: this.mr.licenseCompliance?.license_scanning?.full_report_path,
      };
    },
    newLicenses() {
      return this.collapsedData.new_licenses || 0;
    },
    existingLicenses() {
      return this.collapsedData.existing_licenses || 0;
    },
    hasBaseReportLicenses() {
      return this.existingLicenses > 0;
    },
    hasDeniedLicense() {
      return this.collapsedData.has_denied_licenses;
    },
    hasApprovalRequired() {
      return Boolean(this.collapsedData.approval_required);
    },
    summaryText() {
      if (this.newLicenses === 0) {
        if (this.hasBaseReportLicenses) {
          return s__('LicenseCompliance|License Compliance detected no new licenses');
        }
        return s__('LicenseCompliance|License Compliance detected no licenses for the source branch only');
      }

      if (this.hasApprovalRequired && this.hasDeniedLicense) {
        if (this.hasBaseReportLicenses) {
          return n__(
            'LicenseCompliance|License Compliance detected %d new license and policy violation; approval required',
            'LicenseCompliance|License Compliance detected %d new licenses and policy violations; approval required',
            this.newLicenses,
          );
        }
        return n__(
          'LicenseCompliance|License Compliance detected %d license and policy violation for the source branch only; approval required',
          'LicenseCompliance|License Compliance detected %d licenses and policy violations for the source branch only; approval required',
          this.newLicenses,
        );
      }

      if (this.hasBaseReportLicenses && !this.hasDeniedLicense) {
        return n__(
          'LicenseCompliance|License Compliance detected %d new license',
          'LicenseCompliance|License Compliance detected %d new licenses',
          this.newLicenses,
        );
      }

      if (this.hasBaseReportLicenses && this.hasDeniedLicense) {
        return n__(
          'LicenseCompliance|License Compliance detected %d new license and policy violation',
          'LicenseCompliance|License Compliance detected %d new licenses and policy violations',
          this.newLicenses,
        );
      }

      if (!this.hasBaseReportLicenses && this.hasDeniedLicense) {
        return n__(
          'LicenseCompliance|License Compliance detected %d license and policy violation for the source branch only',
          'LicenseCompliance|License Compliance detected %d licenses and policy violations for the source branch only',
          this.newLicenses,
        );
      }

      return n__(
        'LicenseCompliance|License Compliance detected %d license for the source branch only',
        'LicenseCompliance|License Compliance detected %d licenses for the source branch only',
        this.newLicenses,
      );
    },
    summary() {
      return {
        title: this.summaryText,
      };
    },
    statusIcon() {
      if (this.newLicenses === 0) {
        return EXTENSION_ICONS.success;
      }
      return EXTENSION_ICONS.warning;
    },
    sections() {
      const licenses = this.licenseReport.new_licenses || [];

      // Transform each license to the format expected by report.vue
      const transformedLicenses = licenses.map((license) => {
        const approvalStatus = license.classification?.approval_status || 'unclassified';
        let supportingText;
        let actions;

        if (
          approvalStatus === LICENSE_APPROVAL_STATUS.ALLOWED ||
          approvalStatus === LICENSE_APPROVAL_STATUS.UNCLASSIFIED
        ) {
          // For ALLOWED and UNCLASSIFIED: show "Used by X packages" as clickable link
          actions = [
            {
              text: n__('Used by %d package', 'Used by %d packages', license.dependencies?.length || 0),
              href: this.licenseCompliancePaths?.fullReport || '#',
            },
          ];
        } else {
          // For DENIED: show dependency names as text (not clickable)
          supportingText =
            license.dependencies?.length > 0
              ? sprintf(s__('LicenseCompliance|Used by %{dependencies}'), {
                  dependencies: parseDependencies(license.dependencies),
                })
              : '';
        }

        return {
          status: approvalStatus,
          icon: {
            name: APPROVAL_STATUS_TO_ICON[approvalStatus] || EXTENSION_ICONS.notice,
          },
          link: {
            href: license.url,
            text: license.name,
          },
          supportingText,
          actions,
        };
      });

      // Group by status
      const groupedLicenses = transformedLicenses.reduce(
        (groups, license) => ({
          ...groups,
          [license.status]: [...(groups[license.status] || []), license],
        }),
        {},
      );

      // Build sections in order: Denied, Uncategorized, Allowed
      const licenseSections = [
        ...(groupedLicenses.denied?.length > 0
          ? [
              {
                header: s__('LicenseCompliance|Denied'),
                text: s__("LicenseCompliance|Out-of-compliance with the project's policies and should be removed"),
                children: groupedLicenses.denied,
              },
            ]
          : []),
        ...(groupedLicenses.unclassified?.length > 0
          ? [
              {
                header: s__('LicenseCompliance|Uncategorized'),
                text: s__('LicenseCompliance|No policy matches this license'),
                children: groupedLicenses.unclassified,
              },
            ]
          : []),
        ...(groupedLicenses.allowed?.length > 0
          ? [
              {
                header: s__('LicenseCompliance|Allowed'),
                text: s__('LicenseCompliance|Acceptable for use in this project'),
                children: groupedLicenses.allowed,
              },
            ]
          : []),
      ];

      return licenseSections;
    },
    actionButtons() {
      return [
        {
          text: s__('ciReport|Full report'),
          href: this.licenseCompliancePaths?.fullReport || '#',
          target: '_self',
        },
      ];
    },
    helpPopover() {
      return {
        options: { title: s__('ciReport|License scan results') },
        content: {
          text: s__('ciReport|Detects known vulnerabilities in your software dependencies.'),
          learnMorePath: helpPagePath('user/compliance/license_approval_policies', {
            anchor: 'criteria-to-compare-licenses-detected-in-the-merge-request-branch-to-licenses-in-the-default-branch',
          }),
        },
      };
    },
  },
  mounted() {
    this.fetchData();
  },
  beforeDestroy() {
    this.activePolls.forEach((poll) => poll.stop());
  },
  methods: {
    async fetchData() {
      const { collapsed, expanded } = this.licenseCompliancePaths || {};

      // Fetch collapsed data (for summary)
      if (collapsed) {
        try {
          const data = await this.fetchWithPolling(collapsed);
          if (data) {
            this.collapsedData = data;
          }
        } catch (error) {
          this.summaryError = this.$options.i18n.error;
        }
      }

      // Fetch expanded data (for content)
      if (expanded) {
        try {
          const data = await this.fetchWithPolling(expanded);
          if (data) {
            this.licenseReport = data;
          }
        } catch (error) {
          this.contentError = this.$options.i18n.error;
        }
      }

      this.isLoading = false;
    },
    fetchWithPolling(endpoint) {
      return new Promise((resolve, reject) => {
        const poll = new Poll({
          resource: {
            fetchData: () => axios.get(endpoint),
          },
          method: 'fetchData',
          successCallback: (response) => {
            const headers = normalizeHeaders(response.headers);

            // If POLL-INTERVAL header exists, keep polling (don't resolve yet)
            if (headers['POLL-INTERVAL']) {
              return;
            }

            resolve(response.data);
          },
          errorCallback: (error) => {
            reject(error);
          },
        });

        poll.makeRequest();
        this.activePolls.push(poll);
      });
    },
  },
};
</script>

<template>
  <report
    :summary="summary"
    :status-icon-name="statusIcon"
    :sections="sections"
    :action-buttons="actionButtons"
    :help-popover="helpPopover"
    :is-loading="isLoading"
    :loading-text="$options.i18n.loading"
    :summary-error="summaryError"
    :content-error="contentError"
  />
</template>
