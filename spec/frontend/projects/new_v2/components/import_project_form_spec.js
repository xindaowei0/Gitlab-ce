import { nextTick } from 'vue';
import { shallowMountExtended, mountExtended } from 'helpers/vue_test_utils_helper';
import ImportProjectForm from '~/projects/new_v2/components/import_project_form.vue';
import waitForPromises from 'helpers/wait_for_promises';

describe('Import Project Form', () => {
  let wrapper;

  const createComponent = (props = {}, mountFn) => {
    return mountFn(ImportProjectForm, {
      propsData: {
        ...props,
      },
    });
  };

  const findNextButton = () => wrapper.findByTestId('import-project-next-button');
  const findBackButton = () => wrapper.findByTestId('import-project-back-button');

  // TODO: Add tests when full import_project_form functionality is implemented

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
