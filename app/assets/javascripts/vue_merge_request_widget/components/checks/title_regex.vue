<script>
import { GlSprintf, GlLoadingIcon } from '@gitlab/ui';
import mergeRequestQueryVariablesMixin from '../../mixins/merge_request_query_variables';
import titleRegexSettingQuery from '../../queries/title_regex_setting.query.graphql';
import MergeChecksMessage from './message.vue';
import { FAILURE_REASONS } from './constants';

export default {
  name: 'MergeChecksTitleRegex',
  components: {
    GlSprintf,
    GlLoadingIcon,
    MergeChecksMessage,
  },
  mixins: [mergeRequestQueryVariablesMixin],
  apollo: {
    titleRegex: {
      query: titleRegexSettingQuery,
      variables() {
        return {
          projectPath: this.mr.targetProjectFullPath,
        };
      },
      update: (data) => data?.project?.mergeRequestTitleRegex || null,
    },
  },
  props: {
    check: {
      type: Object,
      required: true,
    },
    mr: {
      type: Object,
      required: false,
      default: () => ({}),
    },
  },
  data() {
    return {
      titleRegex: null,
    };
  },
  message: FAILURE_REASONS.title_regex,
};
</script>

<template>
  <merge-checks-message :check="check">
    <template #reason>
      <gl-sprintf :message="$options.message">
        <template #regex>
          <gl-loading-icon v-if="$apollo.queries.titleRegex.loading" size="sm" class="gl-mt-1" />
          <code v-else class="gl-ml-2">{{ titleRegex }}</code>
        </template>
      </gl-sprintf>
    </template>
  </merge-checks-message>
</template>
