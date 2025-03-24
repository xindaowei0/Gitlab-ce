<script>
import RunnersList from '~/ci/runner/components/runner_list.vue';
import RunnerActionsCell from '~/ci/runner/project_runner_settings/components/runner_actions_cell.vue';

export default {
  name: 'GroupRunnerShowApp',
  components: {
    RunnersList,
    RunnerActionsCell,
  },
  inject: [
    'canCreateRunner',
    'allowRegistrationToken',
    'registrationToken',
    'projectId',
    'projectRunners',
    'newProjectRunnerPath',
    'assignableRunners',
    'groupRunners',
    'instanceRunners',
    'instanceRunnersCount',
  ],
  // data() {
  //   return {
  //     runner: null,
  //   };
  // },
  methods: {
    transformData(data) {
      return data.map((item) => {
        // Create a deep copy of the item to avoid mutation
        const newItem = JSON.parse(JSON.stringify(item));

        newItem.shortSha = newItem.short_sha;
        newItem.createdAt = newItem.created_at;
        newItem.updatedAt = newItem.updated_at;
        newItem.paused = !newItem.active;
        newItem.tagList = newItem.tag_list;
        newItem.runnerType = newItem.runner_type.toUpperCase();
        newItem.contactedAt = newItem.contacted_at;
        newItem.shortSha = newItem.contacted_at;

        return newItem;
      });
    },
  },
};
</script>
<!-- eslint-disable @gitlab/vue-require-i18n-strings -->
<template>
  <div>
    <details>
      <summary>⚠️ Debug ⚠️</summary>
      <ul style="padding: 20px; background: hotpink">
        <li>
          CanCreateRunner?
          <pre>{{ canCreateRunner }}</pre>
        </li>
        <li>
          allowRegistrationToken
          <pre>{{ allowRegistrationToken }}</pre>
        </li>
        <li>
          registrationToken
          <pre>{{ registrationToken }}</pre>
        </li>
        <li>
          projectId
          <pre>{{ projectId }}</pre>
        </li>
        <li>
          Project:
          <pre>{{ projectRunners }}</pre>
        </li>
        <li>
          newProjectRunnerPath:
          <pre>{{ newProjectRunnerPath }}</pre>
        </li>
        <li>
          Assignable runners:
          <pre>{{ assignableRunners }}</pre>
        </li>
        <li>
          Group:
          <pre>{{ groupRunners }}</pre>
        </li>
        <li>
          Instance:
          <pre>{{ instanceRunners }}</pre>
        </li>
      </ul>
    </details>

    <h2>Project runners {{ projectRunners.length }}</h2>
    <runners-list :runners="projectRunners" no-owner>
      <template #runner-actions-cell="{ runner }">
        <runner-actions-cell :runner="runner" />
      </template>
    </runners-list>

    <pre>{{ projectRunners }}</pre>

    <h2>Instance runners {{ instanceRunnersCount }}</h2>
    <runners-list no-owner :runners="transformData(instanceRunners)" />
  </div>
</template>
