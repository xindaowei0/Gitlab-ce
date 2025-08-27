import { formatGraphQLGroupsAndProjects } from '~/vue_shared/components/nested_groups_projects_list/formatter';

export const formatSubgroupsAndProjects = (items) =>
  formatGraphQLGroupsAndProjects(
    items,
    (group) => ({
      editPath: group.editPath,
      avatarLabel: group.name,
    }),
    (project) => ({
      editPath: project.editPath,
      avatarLabel: project.name,
    }),
  );
