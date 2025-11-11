<script>
import { GlTabs, GlTab, GlLink, GlSprintf } from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';
import BoundarySelector from './boundary_selector.vue';

export default {
  name: 'FineGrainedScope',
  components: {
    GlTabs,
    GlTab,
    GlLink,
    GlSprintf,
    BoundarySelector,
  },
  data() {
    return {
      filter: '',
      namespaces: [],
    };
  },
  scopesHelpPagePath: helpPagePath('user/profile/personal_access_tokens', {
    anchor: 'personal-access-token-scopes',
  }),
};
</script>

<template>
  <div>
    <h2 class="gl-mb-2 gl-text-lg">{{ s__('AccessTokens|Define scope') }}</h2>
    <p class="gl-text-subtle">
      <gl-sprintf
        :message="
          s__(
            'AccessTokens|Scopes set the permissions granted to your token. Add only the minimum permissions needed for your token. %{linkStart}Learn more here%{linkEnd}.',
          )
        "
      >
        <template #link="{ content }">
          <gl-link :href="$options.scopesHelpPagePath">{{ content }}</gl-link>
        </template>
      </gl-sprintf>
    </p>

    <gl-tabs>
      <gl-tab :title="s__('AccessTokens|Group and project')" lazy class="gl-mt-4">
        <p class="gl-font-bold">{{ s__('AccessTokens|Group and project access') }}</p>

        <boundary-selector :filter.sync="filter" :namespaces.sync="namespaces" />
      </gl-tab>
      <gl-tab :title="s__('AccessTokens|User')" lazy />
    </gl-tabs>
  </div>
</template>
