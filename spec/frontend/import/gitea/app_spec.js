import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import App from '~/import/gitea/app.vue';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';

describe('Import from Gitea app', () => {
  let wrapper;

  const createComponent = (props = {}) => {
    wrapper = shallowMountExtended(App, {
      propsData: {
        backButtonPath: 'https://gitlab.com',
        namespaceId: '1',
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
