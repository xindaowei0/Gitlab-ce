import { mountExtended } from 'helpers/vue_test_utils_helper';
import UserMenuProjectStudioSection from '~/super_sidebar/components/user_menu_project_studio_section.vue';

describe('UserMenuProjectStudioSection', () => {
  let wrapper;

  const findFeedbackItem = () => wrapper.findByTestId('project-studio-feedback-link');

  const createComponent = () => {
    wrapper = mountExtended(UserMenuProjectStudioSection);
  };

  describe('feedback link', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders the provide feedback item', () => {
      const feedbackItem = findFeedbackItem();
      expect(feedbackItem.exists()).toBe(true);
    });

    it('provides correct feedback URL', () => {
      const feedbackItem = findFeedbackItem();
      expect(feedbackItem.props('href')).toBe(
        'https://gitlab.com/gitlab-org/gitlab/-/issues/577554',
      );
    });
  });
});
