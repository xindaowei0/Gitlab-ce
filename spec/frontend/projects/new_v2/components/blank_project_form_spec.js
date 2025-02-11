import { nextTick } from 'vue';
import { shallowMountExtended, mountExtended } from 'helpers/vue_test_utils_helper';
import BlankProjectForm from '~/projects/new_v2/components/blank_project_form.vue';
import waitForPromises from 'helpers/wait_for_promises';

describe('Blank Project Form', () => {
  let wrapper;

  const createComponent = (props = {}, mountFn) => {
    return mountFn(BlankProjectForm, {
      propsData: {
        ...props,
      },
    });
  };

  const findCreateButton = () => wrapper.findByTestId('create-project-button');
  const findBackButton = () => wrapper.findByTestId('create-project-back-button');

  // TODO: Add tests when full blank_project functionality is implemented

  it('renders the option to Create Project', () => {
    wrapper = createComponent({ option: { title: 'Create a project' } }, shallowMountExtended);
    expect(findCreateButton().text()).toBe('Create project');
  });

  it(`emits the "back" event when the back button is clicked`, async () => {
    wrapper = createComponent({ option: { title: 'Create a project' } }, mountExtended);
    const backButton = findBackButton();

    backButton.trigger('click');
    await waitForPromises();
    await nextTick();
    expect(wrapper.emitted('back')).toHaveLength(1);
  });
});
