import Vue from 'vue';
import { parseBoolean } from '~/lib/utils/common_utils';
import MoreActionsDropdown from '~/milestones/components/more_actions_dropdown.vue';

export default function InitMoreActionsDropdown() {
  const el = document.getElementById('js-vue-milestone-actions');

  if (!el) {
    return false;
  }

  const {
    id,
    title,
    isActive,
    milestoneUrl,
    editUrl,
    closeUrl,
    reopenUrl,
    promoteUrl,
    groupName,
    issueCount,
    mergeRequestCount,
  } = el.dataset;

  return new Vue({
    el,
    name: 'MoreActionsDropdownRoot',
    provide: {
      id: Number(id),
      title,
      isActive: parseBoolean(isActive),
      milestoneUrl,
      editUrl,
      closeUrl,
      reopenUrl,
      promoteUrl,
      groupName,
      issueCount: Number(issueCount),
      mergeRequestCount: Number(mergeRequestCount),
    },
    render: (createElement) => createElement(MoreActionsDropdown),
  });
}
