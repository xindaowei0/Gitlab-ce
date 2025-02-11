import { nextTick } from 'vue';
import { shallowMountExtended, mountExtended } from 'helpers/vue_test_utils_helper';
import CICDProjectForm from '~/projects/new_v2/components/ci_cd_project_form.vue';
import waitForPromises from 'helpers/wait_for_promises';

describe('CI/CD Project Form', () => {
  let wrapper;

  const createComponent = (props = {}, mountFn) => {
    return mountFn(CICDProjectForm, {
      propsData: {
        ...props,
      },
    });
  };

  const findCreateButton = () => wrapper.findByTestId('create-cicd-project-button');
  const findBackButton = () => wrapper.findByTestId('create-cicd-project-back-button');

  // TODO: Add tests when full ci_cd_project_form functionality is implemented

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
