import { GlButton, GlDisclosureDropdown, GlDisclosureDropdownItem } from '@gitlab/ui';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import waitForPromises from 'helpers/wait_for_promises';
import axios from '~/lib/utils/axios_utils';
import LabelSubscriptionActions from '~/labels/components/label_subscription_actions.vue';
import {
  LABEL_SUBSCRIPTION_GROUP_LEVEL,
  LABEL_SUBSCRIPTION_PROJECT_LEVEL,
  LABEL_SUBSCRIPTION_UNSUBSCRIBED,
} from '~/labels/constants';

describe('LabelSubscriptionActions', () => {
  let wrapper;

  const defaultPropsData = {
    canSubscribeInDifferentLevels: true,
    initialStatus: 'unsubscribed',
    labelType: 'group',
    toggleSubscriptionGroupLabelPath: '/groups/my-test-group/-/labels/1/toggle_subscription',
    toggleSubscriptionProjectLabelPath:
      '/my-test-group/my-test-project/-/labels/1/toggle_subscription',
  };

  const projectLabelData = {
    canSubscribeInDifferentLevels: false,
    initialStatus: 'unsubscribed',
    labelType: 'project',
    toggleSubscriptionProjectLabelPath:
      '/my-test-group/my-test-project/-/labels/2/toggle_subscription',
  };

  const groupLabelData = {
    canSubscribeInDifferentLevels: false,
    initialStatus: 'unsubscribed',
    labelType: 'group',
    toggleSubscriptionGroupLabelPath: '/groups/my-test-group/-/labels/3/toggle_subscription',
  };

  const createComponent = (propsData = {}) => {
    wrapper = mountExtended(LabelSubscriptionActions, {
      propsData: {
        ...defaultPropsData,
        ...propsData,
      },
    });
  };

  const findButton = () => wrapper.findComponent(GlButton);
  const findDisclosureDropdown = () => wrapper.findComponent(GlDisclosureDropdown);
  const findDisclosureDropdownItems = () => wrapper.findAllComponents(GlDisclosureDropdownItem);
  const findSubscribeAtProjectLevelButton = () =>
    wrapper.findByTestId('subscribe-at-project-lvl-btn');
  const findSubscribeAtGroupLevelButton = () => wrapper.findByTestId('subscribe-at-group-lvl-btn');

  describe('Subscribe in different levels', () => {
    it('renders `GlDisclosureDropdown` with expected props', () => {
      createComponent();

      expect(findDisclosureDropdown().props()).toMatchObject({
        category: 'secondary',
        size: 'small',
        toggleText: 'Subscribe',
        disabled: false,
        loading: false,
      });
    });

    it('renders dropdown actions', () => {
      createComponent();

      const [
        subscribeAtProjectLvlItem,
        subscribeAtGroupLvlItem,
      ] = findDisclosureDropdownItems().wrappers;

      expect(subscribeAtProjectLvlItem.props('item')).toMatchObject({
        text: 'Subscribe at project level',
        action: expect.any(Function),
      });

      expect(subscribeAtGroupLvlItem.props('item')).toMatchObject({
        text: 'Subscribe at group level',
        action: expect.any(Function),
      });
    });

    it('subscribes at project level', async () => {
      createComponent();

      jest.spyOn(axios, 'post').mockImplementation((url) => {
        expect(url).toBe(defaultPropsData.toggleSubscriptionProjectLabelPath);
        return Promise.resolve({});
      });

      findSubscribeAtProjectLevelButton().trigger('click');

      await waitForPromises();
      expect(wrapper.vm.$data.status).toBe(LABEL_SUBSCRIPTION_PROJECT_LEVEL);
    });

    it('subscribes at group level', async () => {
      createComponent();

      jest.spyOn(axios, 'post').mockImplementation((url) => {
        expect(url).toBe(defaultPropsData.toggleSubscriptionGroupLabelPath);
        return Promise.resolve({});
      });

      findSubscribeAtGroupLevelButton().trigger('click');

      await waitForPromises();
      expect(wrapper.vm.$data.status).toBe(LABEL_SUBSCRIPTION_GROUP_LEVEL);
    });
  });

  describe('group subscription', () => {
    it('renders subscribe to group button', () => {
      createComponent(groupLabelData);

      const button = findButton();

      expect(button.text()).toBe('Subscribe');
      expect(button.props()).toMatchObject({
        category: 'secondary',
        variant: 'default',
        size: 'small',
        loading: false,
        disabled: false,
      });
      expect(button.attributes('title')).toBe('Subscribe at group level');
    });

    it('subscribes at group level', async () => {
      createComponent(groupLabelData);

      jest.spyOn(axios, 'post').mockImplementation((url) => {
        expect(url).toBe(groupLabelData.toggleSubscriptionGroupLabelPath);
        return Promise.resolve({});
      });

      findButton().trigger('click');

      await waitForPromises();
      expect(wrapper.vm.$data.status).toBe(LABEL_SUBSCRIPTION_GROUP_LEVEL);
    });

    it('renders unsubscribe button', () => {
      createComponent({
        ...groupLabelData,
        initialStatus: LABEL_SUBSCRIPTION_GROUP_LEVEL,
      });

      const button = findButton();

      expect(button.text()).toBe('Unsubscribe');
      expect(button.attributes('title')).toBe('Unsubscribe at group level');
    });

    it('unsubscribes at group level', async () => {
      createComponent({
        ...groupLabelData,
        initialStatus: LABEL_SUBSCRIPTION_GROUP_LEVEL,
      });

      jest.spyOn(axios, 'post').mockImplementation((url) => {
        expect(url).toBe(groupLabelData.toggleSubscriptionGroupLabelPath);
        return Promise.resolve({});
      });

      findButton().trigger('click');

      await waitForPromises();
      expect(wrapper.vm.$data.status).toBe(LABEL_SUBSCRIPTION_UNSUBSCRIBED);
    });
  });

  describe('project subscription', () => {
    it('renders subscribe to project button', () => {
      createComponent(projectLabelData);

      const button = findButton();

      expect(button.text()).toBe('Subscribe');
      expect(button.attributes('title')).toBe('Subscribe at project level');
    });

    it('subscribes at project level', async () => {
      createComponent(projectLabelData);

      jest.spyOn(axios, 'post').mockImplementation((url) => {
        expect(url).toBe(projectLabelData.toggleSubscriptionProjectLabelPath);
        return Promise.resolve({});
      });

      findButton().trigger('click');

      await waitForPromises();
      expect(wrapper.vm.$data.status).toBe(LABEL_SUBSCRIPTION_PROJECT_LEVEL);
    });

    it('renders unsubscribe button', () => {
      createComponent({
        ...groupLabelData,
        initialStatus: LABEL_SUBSCRIPTION_PROJECT_LEVEL,
      });

      const button = findButton();

      expect(button.text()).toBe('Unsubscribe');
      expect(button.attributes('title')).toBe('Unsubscribe at project level');
    });

    it('unsubscribes at project level', async () => {
      createComponent({
        ...projectLabelData,
        initialStatus: LABEL_SUBSCRIPTION_PROJECT_LEVEL,
      });

      jest.spyOn(axios, 'post').mockImplementation((url) => {
        expect(url).toBe(projectLabelData.toggleSubscriptionProjectLabelPath);
        return Promise.resolve({});
      });

      findButton().trigger('click');

      await waitForPromises();
      expect(wrapper.vm.$data.status).toBe(LABEL_SUBSCRIPTION_UNSUBSCRIBED);
    });
  });
});
