<script>
import { GlIcon } from '@gitlab/ui';
import { createAlert, VARIANT_SUCCESS } from '~/alert';
import { TYPENAME_CI_RUNNER } from '~/graphql_shared/constants';
import { convertToGraphQLId } from '~/graphql_shared/utils';
import { visitUrl } from '~/lib/utils/url_utility';

import RunnerHeader from '../components/runner_header.vue';
import RunnerHeaderActions from '../components/runner_header_actions.vue';
import RunnerDetails from '../components/runner_details.vue';
import RunnerJobs from '../components/runner_jobs.vue';

import { I18N_FETCH_ERROR } from '../constants';
import runnerQuery from '../graphql/show/runner.query.graphql';
import { captureException } from '../sentry_utils';
import { saveAlertToLocalStorage } from '../local_storage_alert/save_alert_to_local_storage';

export default {
  name: 'GroupRunnerShowApp',
  components: {
    RunnerHeader,
    RunnerHeaderActions,
    RunnerDetails,
    RunnerJobs,
    GlIcon,
  },
  props: {
    runnerId: {
      type: String,
      required: true,
    },
    runnersPath: {
      type: String,
      required: true,
    },
    editGroupRunnerPath: {
      type: String,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      runner: null,
    };
  },
  apollo: {
    runner: {
      query: runnerQuery,
      variables() {
        return {
          id: convertToGraphQLId(TYPENAME_CI_RUNNER, this.runnerId),
        };
      },
      error(error) {
        createAlert({ message: I18N_FETCH_ERROR });

        this.reportToSentry(error);
      },
    },
  },
  methods: {
    reportToSentry(error) {
      captureException({ error, component: this.$options.name });
    },
    onDeleted({ message }) {
      saveAlertToLocalStorage({ message, variant: VARIANT_SUCCESS });
      visitUrl(this.runnersPath);
    },
  },
};
</script>
<template>
  <div class="gl-flex gl-flex-col gl-gap-3">
    <runner-header v-if="runner" :runner="runner">
      <template #info>
        <p class="gl-inline-flex gl-items-center gl-gap-2">
          <gl-icon name="information-o" />
          {{ s__('Runners|Shows only jobs in projects you have access to.') }}
        </p>
      </template>
      <template #actions>
        <runner-header-actions
          :runner="runner"
          :edit-path="editGroupRunnerPath"
          @deleted="onDeleted"
        />
      </template>
    </runner-header>
    <runner-details v-if="runner" :runner="runner" />
    <runner-jobs v-if="runner" :runner="runner" class="gl-mt-5" />
  </div>
</template>
