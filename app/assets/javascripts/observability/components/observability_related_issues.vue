<script>
import { uniqueId } from 'lodash';
import RelatedIssuesBlock from '~/related_issues/components/related_issues_block.vue';
import { TYPE_ISSUE } from '~/issues/constants';
import { createAlert } from '~/alert';
import { s__ } from '~/locale';
import { ISSUE_PATH_ID_SEPERATOR } from '../constants';

export default {
  components: {
    RelatedIssuesBlock,
  },
  props: {
    issues: {
      type: Array,
      required: true,
    },
    fetchingIssues: {
      type: Boolean,
      required: true,
    },
    error: {
      type: Error,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      alertContainerClass: uniqueId('observability-related-issues-alert-'),
    };
  },
  watch: {
    error: {
      handler(e) {
        if (e) {
          // Wait for this component to render
          this.$nextTick(() => {
            createAlert({
              error: e,
              message: s__(
                'Observability|Error: Failed to load related issues. Try reloading the page.',
              ),
              parent: this.$el,
              captureError: true,
              containerSelector: `.${this.alertContainerClass}`,
            });
          });
        }
      },
      immediate: true,
    },
  },
  TYPE_ISSUE,
  ISSUE_PATH_ID_SEPERATOR,
  HELP_PATH: '#',
};
</script>

<template>
  <section>
    <div data-testid="alert-container" :class="alertContainerClass"></div>
    <related-issues-block
      :help-path="$options.HELP_PATH"
      :is-fetching="fetchingIssues"
      :related-issues="issues"
      :can-admin="false"
      :can-reorder="false"
      :is-form-visible="false"
      :show-categorized-issues="false"
      :issuable-type="$options.TYPE_ISSUE"
      :path-id-separator="$options.ISSUE_PATH_ID_SEPERATOR"
    >
      <template #header-text>
        {{ s__('Observability|Issues') }}
      </template>
      <template #empty-state-message>
        {{
          s__(
            "Observability|Add issues to show that they're related or that one is blocking others.",
          )
        }}
      </template>
    </related-issues-block>
  </section>
</template>
