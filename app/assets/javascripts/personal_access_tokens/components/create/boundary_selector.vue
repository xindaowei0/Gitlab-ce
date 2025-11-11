<script>
import { GlFormRadioGroup, GlFormRadio } from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';

export default {
  name: 'BoundarySelector',
  components: {
    GlFormRadioGroup,
    GlFormRadio,
  },
  props: {
    filter: {
      type: String,
      required: false,
      default: null,
    },
  },
  scopesHelpPagePath: helpPagePath('user/profile/personal_access_tokens', {
    anchor: 'personal-access-token-scopes',
  }),
};
</script>

<template>
  <div>
    <gl-form-radio-group :checked="filter" @change="$emit('update:filter', $event)">
      <gl-form-radio value="PERSONAL_PROJECTS">
        {{ s__('AccessTokens|Only personal projects') }}
      </gl-form-radio>
      <gl-form-radio value="ALL_MEMBERSHIPS">
        {{ s__("AccessTokens|All groups and projects that I'm a member of") }}
      </gl-form-radio>
      <gl-form-radio value="SELECTED_MEMBERSHIPS">
        {{ s__("AccessTokens|Only specific groups or projects that I'm a member of") }}
        <template #help>
          {{ s__('AccessTokens|Adding a group includes its subgroups and projects') }}
        </template>
      </gl-form-radio>
    </gl-form-radio-group>
  </div>
</template>
