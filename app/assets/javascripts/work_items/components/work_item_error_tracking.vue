<script>
import { GlAlert } from '@gitlab/ui';
import Stacktrace from '~/error_tracking/components/stacktrace.vue';
import { __ } from '~/locale';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import workItemErrorTrackingQuery from '../graphql/work_item_error_tracking.query.graphql';
import { findErrorTrackingWidget } from '../utils';

const POLL_INTERVAL = 2000;

export default {
  components: {
    CrudComponent,
    GlAlert,
    Stacktrace,
  },
  props: {
    fullPath: {
      type: String,
      required: true,
    },
    iid: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      errorMessage: '',
      errorTracking: {},
    };
  },
  apollo: {
    errorTracking: {
      query: workItemErrorTrackingQuery,
      variables() {
        return {
          fullPath: this.fullPath,
          iid: this.iid,
        };
      },
      update(data) {
        return findErrorTrackingWidget(data.namespace.workItem) ?? {};
      },
      error(error) {
        this.errorMessage = __('Failed to load stacktrace.');
        Sentry.captureException(error);
      },
    },
  },
  computed: {
    loading() {
      return this.$apollo.queries.errorTracking.loading;
    },
    stackTrace() {
      return this.errorTracking.stackTrace?.nodes.toReversed() ?? [];
    },
    status() {
      return this.errorTracking.status;
    },
  },
  watch: {
    status(status) {
      switch (status) {
        case 'RETRY':
          this.$apollo.queries.errorTracking.startPolling(POLL_INTERVAL);
          break;
        case 'NOT_FOUND':
          this.errorMessage = __('Sentry issue not found.');
          this.$apollo.queries.errorTracking.stopPolling();
          break;
        case 'ERROR':
          this.errorMessage = __('Error tracking service responded with an error.');
          this.$apollo.queries.errorTracking.stopPolling();
          break;
        case 'SUCCESS':
          this.$apollo.queries.errorTracking.stopPolling();
          break;
        default:
          this.$apollo.queries.errorTracking.stopPolling();
      }
    },
  },
  beforeDestroy() {
    // Stop polling, for example when closing a work item drawer
    this.$apollo.queries.errorTracking.stopPolling();
  },
};
</script>

<template>
  <crud-component
    anchor-id="stacktrace"
    is-collapsible
    :is-loading="loading"
    persist-collapsed-state
    :title="__('Stack trace')"
  >
    <template #default>
      <gl-alert v-if="errorMessage" :dismissible="false" variant="danger">
        {{ errorMessage }}
      </gl-alert>
      <stacktrace v-if="stackTrace.length" :entries="stackTrace" />
    </template>
  </crud-component>
</template>
