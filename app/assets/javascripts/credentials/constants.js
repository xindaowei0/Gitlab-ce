import { GlFilteredSearchToken } from '@gitlab/ui';
import { s__, __ } from '~/locale';
import {
  OPERATORS_AFTER_BEFORE,
  OPERATORS_IS,
} from '~/vue_shared/components/filtered_search_bar/constants';
import DateToken from '~/vue_shared/components/filtered_search_bar/tokens/date_token.vue';

export const TOKENS = [
  {
    icon: 'key',
    title: s__('Credentials|Type'),
    type: 'filter',
    token: GlFilteredSearchToken,
    operators: OPERATORS_IS,
    unique: true,
    options: [
      { value: 'gpg_keys', title: s__('Credentials|GPG keys') },
      { value: 'personal_access_tokens', title: s__('Credentials|Personal access tokens') },
      {
        value: 'resource_access_tokens',
        title: s__('Credentials|Project and group access tokens'),
      },
      { value: 'ssh_keys', title: s__('Credentials|SSH keys') },
    ],
  },
  {
    icon: 'status',
    title: s__('Credentials|State'),
    type: 'state',
    token: GlFilteredSearchToken,
    operators: OPERATORS_IS,
    unique: true,
    options: [
      { value: 'active', title: s__('Credentials|Active') },
      { value: 'inactive', title: s__('Credentials|Inactive') },
    ],
  },
  {
    icon: 'remove',
    title: s__('Credentials|Revoked'),
    type: 'revoked',
    token: GlFilteredSearchToken,
    operators: OPERATORS_IS,
    unique: true,
    options: [{ value: 'true', title: __('Yes') }],
  },
  {
    icon: 'history',
    title: s__('Credentials|Created date'),
    type: 'created',
    token: DateToken,
    operators: OPERATORS_AFTER_BEFORE,
    unique: true,
  },
  {
    icon: 'history',
    title: s__('Credentials|Last used date'),
    type: 'last_used',
    token: DateToken,
    operators: OPERATORS_AFTER_BEFORE,
    unique: true,
  },
];
