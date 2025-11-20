import { s__, __ } from '~/locale';

export const RESOURCE_GROUP_NAMES = {
  groups_and_projects: s__('AccessTokens|Groups and projects'),
  team_planning: s__('AccessTokens|Team planning'),
};

export const ACTION_NAMES = {
  read: __('Read'),
  create: __('Create'),
  update: __('Update'),
  delete: __('Delete'),
};

export const RESOURCES = {
  avatar: {
    name: s__('AccessTokens|Avatars'),
    description: s__('AccessTokens|Manage avatars'),
  },
  badge: {
    name: s__('AccessTokens|Badges'),
    description: s__('AccessTokens|Manage badges for groups and projects'),
  },
  member: {
    name: s__('AccessTokens|Members'),
    description: s__('AccessTokens|Manage group and project members'),
  },
  issue: {
    name: __('Issues'),
    description: s__(
      'AccessTokens|Some really long description to test overflow for the resource description when it has an extremely long description. Some really long description to test overflow for the resource description when it has an extremely long description.',
    ),
  },
};
