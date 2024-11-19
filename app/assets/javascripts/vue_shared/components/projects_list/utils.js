import {
  ACTION_EDIT,
  ACTION_DELETE,
  BASE_ACTIONS,
} from '~/vue_shared/components/list_actions/constants';

export const availableGraphQLProjectActions = ({ userPermissions }) => {
  const baseActions = [];

  if (userPermissions.viewEditPage) {
    baseActions.push(ACTION_EDIT);
  }

  if (userPermissions.removeProject) {
    baseActions.push(ACTION_DELETE);
  }

  return baseActions.sort((a, b) => BASE_ACTIONS[a].order - BASE_ACTIONS[b].order);
};
