import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import App from '~/import/bitbucket_server/app.vue';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';

describe('Import from Bitbucket Server app', () => {
  let wrapper;

  const createComponent = (props = {}) => {
    wrapper = shallowMountExtended(App, {
      propsData: {
        backButtonPath: 'https://gitlab.com',
        ...props,
      },
    });
  };

  const findMultiStepForm = () => wrapper.findComponent(MultiStepFormTemplate);

  it('renders a form', () => {
    createComponent();

    expect(findMultiStepForm().exists()).toBe(true);
  });
});
