import { nextTick } from 'vue';
import { shallowMountExtended, mountExtended } from 'helpers/vue_test_utils_helper';
import TemplateProjectForm from '~/projects/new_v2/components/template_project_form.vue';
import waitForPromises from 'helpers/wait_for_promises';

describe('Import Project Form', () => {
  let wrapper;

  const createComponent = (props = {}, mountFn) => {
    return mountFn(TemplateProjectForm, {
      propsData: {
        ...props,
      },
    });
  };

  const findNextButton = () => wrapper.findByTestId('template-project-next-button');
  const findBackButton = () => wrapper.findByTestId('template-project-back-button');

  // TODO: Add tests when full template_project_form functionality is implemented

  it('renders the option to move to Next Step', () => {
    wrapper = createComponent({ option: { title: 'Import project' } }, shallowMountExtended);
    expect(findNextButton().text()).toBe('Next step');
  });

  it(`emits the "back" event when the back button is clicked`, async () => {
    wrapper = createComponent({ option: { title: 'Import project' } }, mountExtended);
    const backButton = findBackButton();

    backButton.trigger('click');
    await waitForPromises();
    await nextTick();
    expect(wrapper.emitted('back')).toHaveLength(1);
  });
});
