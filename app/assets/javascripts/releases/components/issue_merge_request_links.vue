<script>
import { s__, sprintf } from '~/locale';
import _ from 'underscore';

export default {
  name: 'IssueMergeRequestLinks',
  props: {
    milestone: {
      type: Object,
      required: true,
    },
    projectMilestoneIssuesPath: {
      type: String,
      required: true,
    },
    groupMilestoneIssuesPath: {
      type: String,
      required: true,
    },
    projectMilestoneMergeRequestsPath: {
      type: String,
      required: true,
    },
    groupMilestoneMergeRequestsPath: {
      type: String,
      required: true,
    },
  },
  computed: {
    isProjectMilestone() {
      return _.isNumber(this.milestone.project_id);
    },
    queryParam() {
      return `milestone_title=${encodeURIComponent(this.milestone.title)}`;
    },
    issuesHref() {
      return this.isProjectMilestone
        ? this.projectMilestoneIssuesPath
        : this.groupMilestoneIssuesPath;
    },
    mergeRequestsHref() {
      return this.isProjectMilestone
        ? this.projectMilestoneMergeRequestsPath
        : this.groupMilestoneMergeRequestsPath;
    },
    linkText() {
      const linkAttrs = 'target="_blank" rel="noopener noreferrer"';

      return sprintf(
        s__(
          'Releases|View %{issuesLinkStart}Issues%{linkEnd} or %{mrsLinkStart}Merge Requests%{linkEnd} in this release',
        ),
        {
          issuesLinkStart: `<a href="${_.escape(this.issuesHref)}?${
            this.queryParam
          }" ${linkAttrs}>`,
          mrsLinkStart: `<a href="${_.escape(this.mergeRequestsHref)}?${
            this.queryParam
          }" ${linkAttrs}>`,
          linkEnd: '</a>',
        },
        false,
      );
    },
  },
};
</script>
<template>
  <div v-html="linkText"></div>
</template>
