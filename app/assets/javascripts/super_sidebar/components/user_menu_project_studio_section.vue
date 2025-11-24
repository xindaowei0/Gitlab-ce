<script>
import { GlDisclosureDropdownGroup, GlDisclosureDropdownItem, GlIcon } from '@gitlab/ui';
import { s__ } from '~/locale';

export default {
  components: {
    GlDisclosureDropdownGroup,
    GlDisclosureDropdownItem,
    GlIcon,
  },
  computed: {
    provideProjectStudioFeedbackItem() {
      return {
        href: 'https://gitlab.com/gitlab-org/gitlab/-/issues/577554',
        text: s__('Navigation|Provide feedback'),
        extraAttrs: {
          'data-testid': 'project-studio-feedback-link',
        },
      };
    },
  },
};
</script>

<template>
  <gl-disclosure-dropdown-group bordered>
    <gl-disclosure-dropdown-item :item="provideProjectStudioFeedbackItem">
      <template #list-item>
        <gl-icon name="comment-dots" variant="subtle" class="gl-mr-2" />
        {{ s__('Navigation|Provide feedback') }}
      </template>
    </gl-disclosure-dropdown-item>
  </gl-disclosure-dropdown-group>
</template>
