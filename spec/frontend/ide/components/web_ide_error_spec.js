import { GlAlert, GlButton } from '@gitlab/ui';
import { mount } from '@vue/test-utils';
import WebIdeError from '~/ide/components/web_ide_error.vue';
import { useMockLocationHelper } from 'helpers/mock_window_location_helper';

const findButtons = (wrapper) => wrapper.findAllComponents(GlButton);

describe('WebIdeError', () => {
  let wrapper;
  useMockLocationHelper();
  function createWrapper() {
    wrapper = mount(WebIdeError);
  }

  it('renders alert component', () => {
    createWrapper();
    const alert = wrapper.findComponent(GlAlert);

    expect(alert.exists()).toBe(true);
    expect(alert.props('title')).toContain('Failed to load Web IDE');
  });

  it('renders reload page button', () => {
    createWrapper();
    const reloadButton = findButtons(wrapper).at(0);

    expect(reloadButton.exists()).toBe(true);

    reloadButton.vm.$emit('click');
    expect(window.location.reload).toHaveBeenCalled();
  });

  it('renders sign out button', () => {
    createWrapper();
    const signOutButton = findButtons(wrapper).at(1);

    expect(signOutButton.exists()).toBe(true);
  });
});
