import { GlSprintf, GlLink } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import TimeAgoTooltip from '~/vue_shared/components/time_ago_tooltip.vue';
import PublishMessage from '~/packages_and_registries/shared/components/publish_message.vue';
import { useFakeDate } from 'helpers/fake_date';

describe('PublishMessage', () => {
  let wrapper;

  // set the date to June 4, 2020
  useFakeDate(2020, 6, 4);

  const defaultProps = { publishDate: '2020-05-17T14:23:32Z' };
  const groupPageProps = {
    isGroupPage: true,
    projectName: 'example',
    projectUrl: 'http://example.com',
  };

  const findProjectLink = () => wrapper.findComponent(GlLink);

  const createComponent = (props = {}) => {
    wrapper = shallowMount(PublishMessage, {
      stubs: {
        GlSprintf,
        TimeAgoTooltip,
      },
      propsData: {
        ...defaultProps,
        ...props,
      },
    });
  };

  it('renders published date', () => {
    createComponent();

    expect(wrapper.text()).toBe('Published 1 month ago');
  });

  it('renders with author', () => {
    createComponent({
      author: 'Administrator',
    });

    expect(wrapper.text()).toBe('Published by Administrator, 1 month ago');
  });

  describe('when isGroupPage set', () => {
    it('renders with project name', () => {
      createComponent({
        ...groupPageProps,
      });

      expect(wrapper.text()).toBe('Published to example, 1 month ago');
    });

    it('renders link to project url', () => {
      createComponent({
        ...groupPageProps,
      });

      expect(findProjectLink().attributes('href')).toBe('http://example.com');
    });

    it('renders with project name & author', () => {
      createComponent({
        ...groupPageProps,
        author: 'Administrator',
      });

      expect(wrapper.text()).toBe('Published to example by Administrator, 1 month ago');
    });
  });
});
