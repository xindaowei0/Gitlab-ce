import { nextTick } from 'vue';
import { GlFormInput } from '@gitlab/ui';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import BlankProjectForm from '~/projects/new_v2/components/blank_project_form.vue';

jest.mock('~/lib/utils/csrf', () => ({ token: 'mock-csrf-token' }));

describe('Blank Project Form', () => {
  let wrapper;

  const defaultProps = {
    option: {
      title: 'Create blank project',
    },
    namespace: {
      id: '1',
      visibility: 20,
      fullPath: 'root',
      type: 'blank_project',
      isPersonal: true,
    },
  };

  const createComponent = (props = {}) => {
    wrapper = shallowMountExtended(BlankProjectForm, {
      propsData: {
        ...defaultProps,
        ...props,
      },
      provide: {
        userNamespaceFullPath: 'root',
        deplymentTarget: false,
        displaySha256Repository: true,
        allVisibilityLevels: '[0, 10, 20]',
        restrictedVisibilityLevels: '[0]',
      },
      stubs: {
        GlFormInput,
      },
    });
  };

  beforeEach(() => {
    createComponent();
  });

  const findForm = () => wrapper.find('form');
  const findMultiStepFormTemplate = () => wrapper.findComponent(MultiStepFormTemplate);
  const findCreateButton = () => wrapper.findByTestId('create-project-button');
  const findBackButton = () => wrapper.findByTestId('create-project-back-button');
  const findProjectNameInput = () => wrapper.findByTestId('project-name-input');
  const findProjectSlugInput = () => wrapper.findByTestId('project-slug-input');

  describe('form', () => {
    it('passes the correct props to MultiStepFormTemplate', () => {
      expect(findMultiStepFormTemplate().props()).toMatchObject({
        title: defaultProps.option.title,
        currentStep: 2,
        stepsTotal: 2,
      });
    });

    it('renders the form element correctly', () => {
      const form = findForm();

      expect(form.attributes('action')).toBe('/projects');
      expect(form.find('input[type=hidden][name=authenticity_token]').attributes('value')).toBe(
        'mock-csrf-token',
      );
    });

    it('does not submit the form without required fields', () => {
      const submitSpy = jest.spyOn(findForm().element, 'submit');

      findForm().trigger('submit');
      expect(submitSpy).not.toHaveBeenCalled();
    });

    it('submits the form with valid form data', async () => {
      const submitSpy = jest.spyOn(findForm().element, 'submit');

      await findProjectNameInput().setValue('Project 1');
      await findProjectNameInput().trigger('blur');
      await findProjectSlugInput().setValue('project-1');
      await findProjectSlugInput().trigger('blur');
      await nextTick();

      findForm().trigger('submit');
      expect(submitSpy).toHaveBeenCalledWith();
    });
  });

  describe('validation', () => {
    it('shows an error message when project name is cleared', async () => {
      findProjectNameInput().setValue('');
      findProjectNameInput().trigger('blur');
      await nextTick();

      const formGroup = wrapper.findByTestId('project-name-group');
      expect(formGroup.vm.$attrs['invalid-feedback']).toBe('Please enter project name.');
    });

    it('shows an error message when slug is cleared', async () => {
      findProjectSlugInput().setValue('');
      findProjectSlugInput().trigger('blur');
      await nextTick();

      const formGroup = wrapper.findByTestId('project-slug-group');
      expect(formGroup.vm.$attrs['invalid-feedback']).toBe('Please enter project slug.');
    });
  });

  it('renders the option to Create Project', () => {
    expect(findCreateButton().text()).toBe('Create project');
  });

  it(`emits the "back" event when the back button is clicked`, () => {
    findBackButton().vm.$emit('click');
    expect(wrapper.emitted('back')).toHaveLength(1);
  });
});
