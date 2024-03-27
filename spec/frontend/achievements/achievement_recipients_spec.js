import { GlButton } from '@gitlab/ui';
import getGroupAchievementsResponse from 'test_fixtures/graphql/get_group_achievements_response.json';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import AchievementRecipients from '~/achievements/components/achievement_recipients.vue';
import UserAvatarImage from '~/vue_shared/components/user_avatar/user_avatar_image.vue';

describe('Achievements recipients', () => {
  let wrapper;

  const findMoreButton = () => wrapper.findComponent(GlButton);
  const findRecipients = () => wrapper.findAllComponents(UserAvatarImage);

  const mountComponent = ({ collapsedLimit = 10 } = {}) => {
    wrapper = shallowMountExtended(AchievementRecipients, {
      propsData: {
        collapsedLimit,
        recipients:
          getGroupAchievementsResponse.data.group.achievements.nodes[0].userAchievements.nodes,
      },
    });
  };

  describe('when less than collapsedLimit recipients', () => {
    it('should render the expected number of recipients', async () => {
      await mountComponent();

      expect(findRecipients().length).toBe(2);
    });

    it('should not render the more button', async () => {
      await mountComponent();

      expect(findMoreButton().exists()).toBe(false);
    });
  });

  describe('when more than collapsedLimit recipients', () => {
    it('should render the expected number of recipients and no more button', async () => {
      await mountComponent();

      expect(findRecipients().length).toBe(2);
      expect(findMoreButton().exists()).toBe(false);
    });

    it('should render the expected number of recipients and the more button', async () => {
      await mountComponent({ collapsedLimit: 1 });

      expect(findRecipients().length).toBe(1);
      expect(findMoreButton().exists()).toBe(true);
    });

    describe('when clicking the more button', () => {
      it('should render all recipients', async () => {
        await mountComponent({ collapsedLimit: 1 });

        await findMoreButton().vm.$emit('click');

        expect(findRecipients().length).toBe(2);
      });
    });

    describe('when clicking the less button', () => {
      it('should render the expected number of recipients', async () => {
        await mountComponent({ collapsedLimit: 1 });

        await findMoreButton().vm.$emit('click');

        expect(findRecipients().length).toBe(2);

        await findMoreButton().vm.$emit('click');

        expect(findRecipients().length).toBe(1);
      });
    });
  });
});
