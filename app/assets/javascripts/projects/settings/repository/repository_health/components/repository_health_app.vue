<script>
import { getRepositoryHealth } from '~/api/projects_api';

export default {
  name: 'RepositoryHealthApp',
  props: {
    projectId: {
      type: Number,
      required: true,
    },
  },
  data() {
    return {
      repositoryHealth: {},
    };
  },
  mounted() {
    this.fetchRepositoryHealth();
  },
  methods: {
    fetchRepositoryHealth() {
      getRepositoryHealth(this.projectId)
        .then(({ data }) => {
          this.repositoryHealth = data.data;
        })
        .catch((error) => {
          this.error = error;
        });
    },
  },
};
</script>

<template>
  <div>
    {{ s__('ProjectSettings|Repository health') }}
  </div>
</template>
