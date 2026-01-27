<script>
import axios from '~/lib/utils/axios_utils';
import { normalizeHeaders } from '~/lib/utils/common_utils';
import Poll from '~/lib/utils/poll';
import { capitalizeFirstCharacter } from '~/lib/utils/text_utility';
import { SEVERITY_ICONS_MR_WIDGET } from '~/ci/reports/codequality_report/constants';
import { EXTENSION_ICONS } from '~/vue_merge_request_widget/constants';
import { generateText } from '~/vue_merge_request_widget/components/widget/utils';
import { i18n, codeQualityPrefixes } from '~/vue_merge_request_widget/widgets/code_quality/constants';
import Report from '../components/report.vue';

export default {
  name: 'CodeQualityPage',
  i18n,
  components: {
    Report,
  },
  inject: ['codeQualityPaths'],
  data() {
    return {
      isLoading: true,
      summaryError: null,
      contentError: null,
      reportData: {
        new_errors: [],
        resolved_errors: [],
        existing_errors: [],
      },
      activePolls: [],
    };
  },
  computed: {
    newErrors() {
      return this.reportData.new_errors || [];
    },
    resolvedErrors() {
      return this.reportData.resolved_errors || [];
    },
    summary() {
      const { new_errors, resolved_errors } = this.reportData;
      let title;

      if (new_errors?.length >= 1 && resolved_errors?.length >= 1) {
        title = i18n.improvementAndDegradationCopy(
          i18n.findings(resolved_errors, codeQualityPrefixes.fixed),
          i18n.findings(new_errors, codeQualityPrefixes.new),
        );
      } else if (resolved_errors?.length >= 1) {
        title = i18n.singularCopy(i18n.findings(resolved_errors, codeQualityPrefixes.fixed));
      } else if (new_errors?.length >= 1) {
        title = i18n.singularCopy(i18n.findings(new_errors, codeQualityPrefixes.new));
      } else {
        title = i18n.noChanges;
      }

      return { title: generateText(title) };
    },
    statusIcon() {
      if (this.newErrors.length >= 1) {
        return EXTENSION_ICONS.warning;
      }
      if (this.resolvedErrors.length >= 1) {
        return EXTENSION_ICONS.success;
      }
      return EXTENSION_ICONS.neutral;
    },
    content() {
      const items = [];

      // New errors - with clickable link
      this.newErrors.forEach((error, index) => {
        items.push({
          id: `new-${error.fingerprint || index}`,
          text: error.check_name
            ? `${capitalizeFirstCharacter(error.severity)} - ${error.check_name} - ${error.description}`
            : `${capitalizeFirstCharacter(error.severity)} - ${error.description}`,
          link: {
            href: error.web_url,
            text: `${i18n.prependText} ${error.file_path}:${error.line}`,
          },
          icon: {
            name: SEVERITY_ICONS_MR_WIDGET[error.severity],
          },
        });
      });

      // Resolved errors - with supportingText (not clickable) + badge
      this.resolvedErrors.forEach((error, index) => {
        items.push({
          id: `resolved-${error.fingerprint || index}`,
          text: error.check_name
            ? `${capitalizeFirstCharacter(error.severity)} - ${error.check_name} - ${error.description}`
            : `${capitalizeFirstCharacter(error.severity)} - ${error.description}`,
          supportingText: `${i18n.prependText} ${error.file_path}:${error.line}`,
          icon: {
            name: SEVERITY_ICONS_MR_WIDGET[error.severity],
          },
          badge: {
            variant: 'neutral',
            text: i18n.fixed,
          },
        });
      });

      return items;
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
      const { report } = this.codeQualityPaths || {};

      if (report) {
        try {
          const data = await this.fetchWithPolling(report);
          if (data) {
            this.reportData = data;
          }
        } catch (error) {
          this.summaryError = i18n.error;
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
    :content="content"
    :is-loading="isLoading"
    :loading-text="$options.i18n.loading"
    :summary-error="summaryError"
    :content-error="contentError"
  />
</template>
