import { nextTick } from 'vue';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import PickUpWidget from '~/homepage/components/pick_up_widget.vue';
import TimeAgoTooltip from '~/vue_shared/components/time_ago_tooltip.vue';

describe('PickUpWidget', () => {
  let wrapper;

  const mockLastPushEvent = {
    id: 123,
    created_at: '2023-01-01T12:00:00Z',
    ref_name: 'feature-branch',
    branch_name: 'feature-branch',
    show_widget: true,
    project: {
      id: 456,
      name: 'Test Project',
      full_path: 'group/test-project',
    },
    can_create_mr: true,
    create_mr_path:
      '/group/test-project/-/merge_requests/new?merge_request%5Bsource_branch%5D=feature-branch',
  };

  const defaultProps = {
    lastPushEvent: mockLastPushEvent,
  };

  const findWidget = () => wrapper.findByTestId('pick-up-widget-container');
  const findCreateMrButton = () => wrapper.findByTestId('create-merge-request-button');
  const findDismissButton = () => wrapper.findByTestId('dismiss-button');
  const findProjectLink = () => wrapper.findByTestId('project-link');
  const findTimeAgoTooltip = () => wrapper.findComponent(TimeAgoTooltip);

  function createWrapper(props = {}) {
    wrapper = shallowMountExtended(PickUpWidget, {
      propsData: {
        ...defaultProps,
        ...props,
      },
    });
  }

  describe('when widget should be shown', () => {
    beforeEach(() => {
      createWrapper();
    });

    it('renders the widget container', () => {
      expect(findWidget().exists()).toBe(true);
    });

    it('displays the push message with branch name', () => {
      expect(wrapper.text()).toContain('You published branch');
      expect(wrapper.text()).toContain('feature-branch');
    });

    it('renders the project link with correct href', () => {
      const projectLink = findProjectLink();
      expect(projectLink.exists()).toBe(true);
      expect(projectLink.attributes('href')).toBe('/group/test-project');
      expect(projectLink.text()).toBe('Test Project');
    });

    it('renders the time ago tooltip', () => {
      const timeAgoTooltip = findTimeAgoTooltip();
      expect(timeAgoTooltip.exists()).toBe(true);
      expect(timeAgoTooltip.props('time')).toBe('2023-01-01T12:00:00Z');
    });

    it('renders the create merge request button when createMrPath is provided', () => {
      const createMrButton = findCreateMrButton();
      expect(createMrButton.exists()).toBe(true);
      expect(createMrButton.attributes('href')).toBe(
        '/group/test-project/-/merge_requests/new?merge_request%5Bsource_branch%5D=feature-branch',
      );
      expect(createMrButton.text()).toBe('Create merge request');
    });

    it('renders the dismiss button', () => {
      const dismissButton = findDismissButton();
      expect(dismissButton.exists()).toBe(true);
      expect(dismissButton.text()).toBe('Dismiss');
    });
  });

  describe('when widget should not be shown', () => {
    it('does not render the widget when showPickUpWidget is false and no lastPushEvent', () => {
      createWrapper({ lastPushEvent: null });
      expect(findWidget().exists()).toBe(false);
    });

    it('does not render the widget when dismissed', async () => {
      createWrapper();
      expect(findWidget().exists()).toBe(true);

      wrapper.vm.dismissAlert();
      await nextTick();

      expect(findWidget().exists()).toBe(false);
    });
  });

  describe('when create MR button should not be shown', () => {
    it('does not render the create MR button when createMrPath is empty', () => {
      createWrapper({ lastPushEvent: { create_mr_path: '' } });
      expect(findCreateMrButton().exists()).toBe(false);
    });

    it('does not render the create MR button when createMrPath is null', () => {
      createWrapper({ lastPushEvent: { create_mr_path: null } });
      expect(findCreateMrButton().exists()).toBe(false);
    });
  });

  describe('computed properties', () => {
    beforeEach(() => {
      createWrapper();
    });

    it('computes shouldShowWidget correctly', () => {
      expect(wrapper.vm.shouldShowWidget).toBe(true);
    });

    it('computes branchName from ref_name', () => {
      expect(wrapper.vm.branchName).toBe('feature-branch');
    });

    it('computes branchName from branch_name when ref_name is not available', () => {
      createWrapper({
        lastPushEvent: {
          ...mockLastPushEvent,
          ref_name: null,
          branch_name: 'feature-branch',
        },
      });
      expect(wrapper.vm.branchName).toBe('feature-branch');
    });

    it('computes projectName correctly', () => {
      expect(wrapper.vm.projectName).toBe('Test Project');
    });

    it('computes projectPath correctly', () => {
      expect(wrapper.vm.projectPath).toBe('group/test-project');
    });

    it('computes shouldShowCreateMrButton correctly when conditions are met', () => {
      expect(wrapper.vm.shouldShowCreateMrButton).toBe(true);
    });

    it('computes shouldShowCreateMrButton as false when createMrPath is empty', () => {
      createWrapper({ lastPushEvent: { createMrPath: '' } });
      expect(wrapper.vm.shouldShowCreateMrButton).toBe(false);
    });
  });

  describe('edge cases', () => {
    it('handles missing lastPushEvent gracefully', () => {
      createWrapper({ lastPushEvent: null, showPickUpWidget: false });
      expect(wrapper.vm.branchName).toBe('');
      expect(wrapper.vm.projectName).toBe('');
      expect(wrapper.vm.projectPath).toBe('');
    });

    it('handles missing project data gracefully', () => {
      createWrapper({
        lastPushEvent: {
          ...mockLastPushEvent,
          project: null,
        },
      });
      expect(wrapper.vm.projectName).toBe('');
      expect(wrapper.vm.projectPath).toBe('');
    });

    it('shows widget when showPickUpWidget is false but has valid push event data', () => {
      createWrapper({ showPickUpWidget: false });
      // This tests the permissive logic that shows widget if we have valid data
      expect(wrapper.vm.shouldShowWidget).toBe(true);
    });
  });

  describe('dismissal functionality', () => {
    beforeEach(() => {
      createWrapper();
    });

    it('hides the widget when dismissed', async () => {
      expect(findWidget().exists()).toBe(true);

      wrapper.vm.dismissAlert();
      await nextTick();

      expect(wrapper.vm.dismissed).toBe(true);
      expect(wrapper.vm.shouldShowWidget).toBe(false);
      expect(findWidget().exists()).toBe(false);
    });

    it('dismisses widget when dismiss button is clicked', async () => {
      expect(findWidget().exists()).toBe(true);

      findDismissButton().vm.$emit('click');
      await nextTick();

      expect(wrapper.vm.dismissed).toBe(true);
      expect(findWidget().exists()).toBe(false);
    });
  });
});
