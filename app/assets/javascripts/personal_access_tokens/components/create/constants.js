import { s__, __ } from '~/locale';

export const RESOURCE_GROUP_NAMES = {
  administration: s__('AccessTokens|Administration'),
  groups_and_projects: s__('AccessTokens|Groups and projects'),
};

export const ACTION_NAMES = {
  read: __('Read'),
  create: __('Create'),
  update: __('Update'),
  delete: __('Delete'),
};

export const RESOURCES = {
  badge: {
    name: s__('AccessTokens|Badges'),
    description: s__('AccessTokens|Manage badges for projects'),
  },
  deploy_keys: {
    name: __('Deploy keys'),
    description: s__('AccessTokens|Manage deploy keys'),
  },
  issue: {
    name: __('Issues'),
    description: s__(
      'AccessTokens|Some really long description to test overflow for the resource description when it has an extremely long description. Some really long description to test overflow for the resource description when it has an extremely long description.',
    ),
  },
};
