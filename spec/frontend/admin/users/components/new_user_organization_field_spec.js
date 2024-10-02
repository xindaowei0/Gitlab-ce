import { GlAvatarLabeled } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import NewUserOrganizationField from '~/admin/users/components/new_user_organization_field.vue';
import OrganizationRoleField from '~/admin/users/components/organization_role_field.vue';
import { AVATAR_SHAPE_OPTION_RECT } from '~/vue_shared/constants';
import OrganizationSelect from '~/vue_shared/components/entity_select/organization_select.vue';

describe('OrganizationRoleField', () => {
  let wrapper;

  const defaultPropsData = {
    hasOrganizationsExcludingDefault: false,
    defaultOrganization: {
      id: 1,
      name: 'Default',
      web_url: '/-/organizations/default',
      avatarUrl: 'avatar.jpg',
    },
  };

  const createComponent = ({ propsData } = {}) => {
    wrapper = shallowMountExtended(NewUserOrganizationField, {
      propsData: { ...defaultPropsData, ...propsData },
    });
  };

  const findAvatar = () => wrapper.findComponent(GlAvatarLabeled);

  describe('when `hasOrganizationsExcludingDefault` prop is `false`', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders avatar', () => {
      expect(findAvatar().attributes()).toMatchObject({
        'entity-id': defaultPropsData.defaultOrganization.id.toString(),
        'entity-name': defaultPropsData.defaultOrganization.name,
        label: defaultPropsData.defaultOrganization.name,
        shape: AVATAR_SHAPE_OPTION_RECT,
        src: defaultPropsData.defaultOrganization.avatarUrl,
      });
    });
  });

  describe('when `hasOrganizationsExcludingDefault` prop is `true`', () => {
    beforeEach(() => {
      createComponent({ propsData: { hasOrganizationsExcludingDefault: true } });
    });

    it('renders organization select with default organization selected', () => {
      expect(wrapper.findComponent(OrganizationSelect).props('initialSelection')).toEqual({
        text: defaultPropsData.defaultOrganization.name,
        value: defaultPropsData.defaultOrganization.id,
      });
    });
  });

  it('renders role field', () => {
    createComponent();

    expect(wrapper.findComponent(OrganizationRoleField).exists()).toBe(true);
  });
});
