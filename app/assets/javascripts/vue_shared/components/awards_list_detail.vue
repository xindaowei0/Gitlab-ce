<script>
import { GlScrollableTabs, GlTab, GlAvatarLink, GlAvatarLabeled } from '@gitlab/ui';

export default {
  components: {
    GlScrollableTabs,
    GlTab,
    GlAvatarLink,
    GlAvatarLabeled,
  },
  props: {
    awards: {
      type: Array,
      required: true,
    },
  },
  computed: {
    tabs() {
      const EMOJI_THUMBSUP = 'thumbsup';
      const EMOJI_THUMBSDOWN = 'thumbsdown';

      // Merge users who gave same award
      const awardNames = {};
      const tabs = this.awards.reduce((acc, award) => {
        const { name, user } = award;
        if (!awardNames[name]) {
          awardNames[name] = award;
          acc.push({
            name,
            users: [user],
          });
        } else {
          acc.find((a) => a.name === name).users.push(user);
        }

        return acc;
      }, []);

      // Move thumbsup & thumbsdown to the top
      tabs.unshift(
        tabs.splice(
          tabs.findIndex((t) => t.name === EMOJI_THUMBSDOWN),
          1,
        )[0],
      );
      tabs.unshift(
        tabs.splice(
          tabs.findIndex((t) => t.name === EMOJI_THUMBSUP),
          1,
        )[0],
      );

      return tabs;
    },
  },
};
</script>

<template>
  <gl-scrollable-tabs>
    <gl-tab v-for="(tab, i) in tabs" :key="i">
      <template #title>
        <gl-emoji :data-name="tab.name" />
        <span class="gl-ml-2">{{ tab.users.length }}</span>
      </template>
      <p class="gl-ml-3 gl-font-weight-bold">:{{ tab.name }}:</p>
      <ul class="gl-list-style-none gl-overflow-auto gl-p-0 gl-m-0 awarding-users-list">
        <li v-for="(user, j) in tab.users" :key="j" :class="{ 'gl-mt-3': j !== 0 }">
          <gl-avatar-link target="blank" :href="user.webUrl">
            <gl-avatar-labeled
              :label="user.name"
              :sub-label="`@${user.username}`"
              :src="user.avatarUrl"
              :size="32"
            />
          </gl-avatar-link>
        </li>
      </ul>
    </gl-tab>
  </gl-scrollable-tabs>
</template>

<style scoped>
.awarding-users-list {
  min-height: 20vh;
  max-height: 50vh;
}
</style>
