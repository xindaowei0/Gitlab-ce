<script>
import { GlAlert } from '@gitlab/ui';
import { s__ } from '~/locale';
import { helpPagePath } from '~/helpers/help_page_helper';

export default {
  name: 'TopLevelGroupLimitAlert',
  components: {
    GlAlert,
  },
  i18n: {
    titleText: s__('Groups|You have reached the limit of three top-level groups'),
    bodyText: s__(
      'Groups|To create another group, reduce the number of groups you have, or upgrade to a paid tier.',
    ),
    primaryBtnText: s__('Groups|Learn more about free user limits'),
  },
  freeUserLimitHelpPath: helpPagePath('user/free_user_limit#top-level-group-limits'),
};
</script>

<template>
  <gl-alert
    ref="newTopLevelAlert"
    data-testid="new-top-level-alert"
    variant="warning"
    :title="$options.i18n.titleText"
    :primary-button-text="$options.i18n.primaryBtnText"
    :primary-button-link="$options.freeUserLimitHelpPath"
  >
    {{ $options.i18n.bodyText }}
  </gl-alert>
</template>
