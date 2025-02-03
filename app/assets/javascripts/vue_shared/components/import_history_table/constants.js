import { s__ } from '~/locale';

export const SOURCE_TYPES = {
  group: 'group',
  project: 'project',
  file: 'file',
};

export const RELATION_STATUS = {
  inProgress: {
    ariaLabel: s__('Import|Importing'),
    variant: 'warning',
    name: 'spinner',
  },
  complete: {
    ariaLabel: s__('Import|Complete'),
    variant: 'success',
    name: 'check',
  },
  failed: {
    ariaLabel: s__('Import|Failed'),
    variant: 'danger',
    name: 'merge-request-close-m',
  },
};

export const IMPORT_HISTORY_TABLE_STATUS = {
  unstarted: {
    label: s__('Import|Not started'),
    variant: 'neutral',
    icon: 'status-waiting',
  },
  inProgress: {
    label: s__('Import|In progress'),
    variant: 'warning',
    icon: 'status-running',
  },
  complete: {
    label: s__('Import|Complete'),
    variant: 'success',
    icon: 'status-success',
  },
  failed: {
    label: s__('Import|Failed'),
    variant: 'danger',
    icon: 'status-failed',
  },
};
