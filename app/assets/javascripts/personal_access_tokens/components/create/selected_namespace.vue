<script>
import { GlIcon, GlLoadingIcon, GlButton, GlSprintf } from '@gitlab/ui';
import { n__ } from '~/locale';
import groupOrProjectQuery from '../../graphql/group_or_project.query.graphql';

export default {
  name: 'SelectedNamespace',
  components: { GlIcon, GlLoadingIcon, GlButton, GlSprintf },
  props: {
    path: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      groupOrProject: {},
    };
  },
  apollo: {
    groupOrProject: {
      query: groupOrProjectQuery,
      variables() {
        return { fullPath: this.path };
      },
      update(data) {
        return data;
      },
    },
  },
  computed: {
    isLoadingNamespace() {
      return this.$apollo.queries.groupOrProject.loading;
    },
    project() {
      return this.groupOrProject.project;
    },
    group() {
      return this.groupOrProject.group;
    },
    isNamespaceExists() {
      return this.isLoadingNamespace || Boolean(this.project || this.group);
    },
    iconName() {
      if (this.isNamespaceExists) {
        return this.group ? 'group' : 'project';
      }

      return 'error';
    },
    iconVariant() {
      return this.isNamespaceExists ? 'default' : 'danger';
    },
    subGroupsCountMessage() {
      return n__('%d subgroup', '%d subgroups', this.group.descendantGroupsCount);
    },
    projectsCountMessage() {
      return n__('%d project', '%d projects', this.group.projectsCount);
    },
  },
};
</script>

<template>
  <li class="gl-flex gl-items-center">
    <gl-loading-icon v-if="isLoadingNamespace" />
    <gl-icon v-else :name="iconName" :variant="iconVariant" />

    <div class="gl-ml-3" :class="{ 'gl-text-red-500': !isNamespaceExists }">
      {{ path }}
      <div v-if="!isNamespaceExists" class="gl-mt-2 gl-text-sm">
        {{ s__('AccessTokens|Unknown group or project.') }}
      </div>
      <div v-if="group" class="gl-mt-2 gl-text-sm gl-text-subtle">
        <gl-sprintf :message="s__('nounSeries|%{item}, %{nextItem}')">
          <template #item>{{ subGroupsCountMessage }}</template>
          <template #nextItem>{{ projectsCountMessage }}</template>
        </gl-sprintf>
      </div>
    </div>

    <gl-button
      icon="close"
      category="tertiary"
      class="gl-ml-auto"
      :variant="iconVariant"
      @click="$emit('remove')"
    />
  </li>
</template>
