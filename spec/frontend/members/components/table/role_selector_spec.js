import { GlCollapsibleListbox } from '@gitlab/ui';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import { roleDropdownItems } from 'ee/members/utils';
import RoleSelector from '~/members/components/table/role_selector.vue';
import { visitUrl } from '~/lib/utils/url_utility';
import { customRoleMember } from '../../mock_data';

jest.mock('~/lib/utils/url_utility', () => ({
  ...jest.requireActual('~/lib/utils/url_utility'),
  visitUrl: jest.fn(),
}));

describe('Role selector', () => {
  const dropdownItems = roleDropdownItems(customRoleMember);
  let wrapper;

  const createWrapper = ({
    roles = dropdownItems,
    value = dropdownItems.flatten[0],
    loading,
    manageMemberRolesPath,
  } = {}) => {
    wrapper = mountExtended(RoleSelector, {
      propsData: { roles, value, loading },
      provide: { manageMemberRolesPath },
    });
  };

  const findDropdown = () => wrapper.findComponent(GlCollapsibleListbox);
  const getDropdownItem = (id) => wrapper.findByTestId(`listbox-item-${id}`);
  const findRoleName = (id) => getDropdownItem(id).find('[data-testid="role-name"]');
  const findRoleDescription = (id) => getDropdownItem(id).find('[data-testid="role-description"]');

  describe('dropdown component', () => {
    it('shows the dropdown with the expected props', () => {
      createWrapper();

      expect(findDropdown().props()).toMatchObject({
        headerText: 'Change role',
        items: dropdownItems.formatted,
        selected: dropdownItems.flatten[0].value,
        loading: false,
        block: true,
      });
    });

    it.each([true, false])('passes the loading state %s to the dropdown', (loading) => {
      createWrapper({ loading });

      expect(findDropdown().props('loading')).toBe(loading);
    });

    it('passes the selected item to the dropdown', () => {
      createWrapper({ value: dropdownItems.flatten[5] });

      expect(findDropdown().props('selected')).toBe(dropdownItems.flatten[5].value);
    });

    it('emits selected role when role is changed', () => {
      createWrapper();
      findDropdown().vm.$emit('select', dropdownItems.flatten[5].value);

      expect(wrapper.emitted('input')[0][0]).toBe(dropdownItems.flatten[5]);
    });
  });

  describe('dropdown items', () => {
    beforeEach(() => {
      createWrapper();
    });

    describe.each(dropdownItems.flatten)('for role $text', ({ value, text, description }) => {
      it('shows the role name', () => {
        expect(findRoleName(value).text()).toBe(text);
      });

      it('shows the role description if there is one', () => {
        if (description) {
          expect(findRoleDescription(value).text()).toBe(description);
        } else {
          expect(findRoleDescription(value).exists()).toBe(false);
        }
      });
    });
  });

  describe('manage roles link', () => {
    it('shows manage role link when there is a manageMemberRolesPath', () => {
      createWrapper({ manageMemberRolesPath: 'path' });

      expect(findDropdown().props('resetButtonLabel')).toBe('Manage roles');
    });

    it('does not show manage role link when there is no manageMemberRolesPath', () => {
      createWrapper();

      expect(findDropdown().props('resetButtonLabel')).toBe('');
    });

    it('opens manageMemberRolesPath in a new tab when the link is clicked', () => {
      createWrapper({ manageMemberRolesPath: 'path' });
      findDropdown().vm.$emit('reset');

      expect(visitUrl).toHaveBeenCalledTimes(1);
      expect(visitUrl).toHaveBeenCalledWith('path', true);
    });
  });
});
