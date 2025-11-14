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
    project() {
      return this.groupOrProject.project;
    },
    group() {
      return this.groupOrProject.group;
    },
    isValidPath() {
      return Boolean(this.groupOrProject.project || this.groupOrProject.group);
    },
    isGroup() {
      return Boolean(this.groupOrProject.group);
    },
    namespaceName() {
      return this.isGroup
        ? this.groupOrProject.group?.fullName
        : this.groupOrProject.project?.nameWithNamespace;
    },
    icon() {
      return this.isGroup ? 'group' : 'project';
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
    <gl-icon :name="icon" class="gl-mr-3" />

    <div>
      <gl-loading-icon v-if="$apollo.queries.groupOrProject.loading" />
      <span v-else>{{ namespaceName }}</span>
      <div v-if="isGroup" class="gl-mt-2 gl-text-sm gl-text-subtle">
        <gl-sprintf :message="s__('nounSeries|%{item}, %{nextItem}')">
          <template #item>{{ subGroupsCountMessage }}</template>
          <template #nextItem>{{ projectsCountMessage }}</template>
        </gl-sprintf>
      </div>
    </div>

    <gl-button icon="close" category="tertiary" class="gl-ml-auto" @click="$emit('remove')" />
  </li>
</template>
