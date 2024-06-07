import { GlFormGroup } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import MainSettingsForm from '~/profile/edit/components/main_settings.vue';

import { settingsDefaultProvides, mockSettings } from './mock_data';

describe('MainSettingsForm', () => {
  let wrapper;

  const createComponent = (provides = {}) => {
    wrapper = shallowMountExtended(MainSettingsForm, {
      provide: {
        ...settingsDefaultProvides,
        ...provides,
      },
    });
  };

  it('renders form correctly', () => {
    createComponent();

    expect(wrapper.findAllComponents(GlFormGroup)).toHaveLength(5);
  });

  describe('readonly fields', () => {
    it.each`
      provideName           | fieldName
      ${'usernameReadonly'} | ${'name'}
      ${'emailReadonly'}    | ${'email'}
    `('renders $fieldName field as readonly', ({ provideName, fieldName }) => {
      createComponent({
        [provideName]: true,
      });

      expect(wrapper.findByTestId(`profile-edit-${fieldName}`).attributes('readonly')).toBe('true');
    });
  });

  describe('fields state', () => {
    describe('name field state', () => {
      it('should render invalid state when name is empty', () => {
        createComponent({
          mainSettings: {
            ...mockSettings,
            name: '',
          },
        });

        expect(wrapper.findByTestId('profile-edit-name').attributes('state')).toBeUndefined();
      });

      it('should render validate state when name is filled', () => {
        createComponent();

        expect(wrapper.findByTestId('profile-edit-name').attributes('state')).toBe('true');
      });
    });

    describe('email field state', () => {
      it('should render invalid state when email is empty', () => {
        createComponent({
          mainSettings: {
            ...mockSettings,
            email: '',
          },
        });

        expect(wrapper.findByTestId('profile-edit-email').attributes('state')).toBeUndefined();
      });

      it('should render validate state when email is filled', () => {
        createComponent();

        expect(wrapper.findByTestId('profile-edit-email').attributes('state')).toBe('true');
      });
    });
  });
});
