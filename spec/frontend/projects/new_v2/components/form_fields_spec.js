import { nextTick } from 'vue';
import { GlFormInput } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import FormFields from '~/projects/new_v2/components/form_fields.vue';

describe('Project creation form fields component', () => {
  let wrapper;

  const defaultProps = {
    namespace: {
      id: '1',
      fullPath: 'root',
      isPersonal: true,
    },
  };

  const createComponent = (props = {}) => {
    wrapper = shallowMountExtended(FormFields, {
      propsData: {
        ...defaultProps,
        ...props,
      },
      stubs: {
        GlFormInput,
      },
    });
  };

  beforeEach(() => {
    createComponent();
  });

  const findProjectNameInput = () => wrapper.findByTestId('project-name-input');
  const findProjectSlugInput = () => wrapper.findByTestId('project-slug-input');

  it('updates project slug according to a project name', async () => {
    findProjectNameInput().setValue('My Awesome Project 123');
    findProjectNameInput().trigger('keyup');
    await nextTick();

    expect(findProjectSlugInput().element.value).toBe('my-awesome-project-123');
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
});
