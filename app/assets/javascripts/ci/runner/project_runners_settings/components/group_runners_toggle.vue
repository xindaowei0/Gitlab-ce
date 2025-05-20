<script>
import { GlToggle } from '@gitlab/ui';

import groupRunnersEnabledQuery from '../graphql/group_runners_enabled.query.graphql';
import groupRunnersEnabledMutation from '../graphql/group_runners_enabled.mutation.graphql';

export default {
  components: {
    GlToggle,
  },
  props: {
    projectFullPath: {
      type: String,
      required: true,
    },
  },
  emits: ['input', 'error'],
  data() {
    return {
      isLoading: true,
      groupRunnersEnabled: null,
    };
  },
  apollo: {
    groupRunnersEnabled: {
      query: groupRunnersEnabledQuery,
      variables() {
        return { fullPath: this.projectFullPath };
      },
      update(data) {
        return data.project?.ciCdSettings?.groupRunnersEnabled;
      },
      result() {
        this.isLoading = false;
        this.$emit('input', this.groupRunnersEnabled);
      },
    },
  },
  methods: {
    async toggleGroupRunners(value) {
      if (this.isLoading) {
        return;
      }
      this.isLoading = true;
      try {
        const { data } = await this.$apollo.mutate({
          mutation: groupRunnersEnabledMutation,
          variables: {
            input: {
              fullPath: this.projectFullPath,
              groupRunnersEnabled: value,
            },
          },
        });
        if (data.projectCiCdSettingsUpdate.errors.length) {
          throw new Error(data.errors.join(' '));
        }

        this.groupRunnersEnabled = data.projectCiCdSettingsUpdate.ciCdSettings.groupRunnersEnabled;
        this.$emit('input', this.groupRunnersEnabled);
      } catch (error) {
        this.$emit('error', error);
      } finally {
        this.isLoading = false;
      }
    },
  },
};
</script>

<template>
  <gl-toggle
    label-position="left"
    :is-loading="isLoading"
    :label="s__('Runners|Enable group runners for this project')"
    :value="groupRunnersEnabled"
    @change="toggleGroupRunners"
  />
</template>
