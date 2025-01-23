import { GlFormInputGroup, GlDisclosureDropdown, GlDisclosureDropdownGroup } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import { stubComponent } from 'helpers/stub_component';
import CompactCodeDropdown from '~/vue_shared/components/code_dropdown/compact_code_dropdown.vue';
import CodeDropdownCloneItem from '~/vue_shared/components/code_dropdown/code_dropdown_clone_item.vue';
import CodeDropdownDownloadItem from '~/vue_shared/components/code_dropdown/code_dropdown_download_item.vue';
import CodeDropdownIdeGroup from '~/vue_shared/components/code_dropdown/code_dropdown_ide_group.vue';

describe('Compact Code Dropdown Button', () => {
  let wrapper;
  const sshUrl = 'ssh://foo.bar';
  const httpUrl = 'http://foo.bar';
  const httpsUrl = 'https://foo.bar';
  const xcodeUrl = 'xcode://foo.bar';
  const currentPath = null;
  const directoryDownloadLinks = [
    { text: 'zip', path: `${httpUrl}/archive.zip` },
    { text: 'tar.gz', path: `${httpUrl}/archive.tar.gz` },
    { text: 'tar.bz2', path: `${httpUrl}/archive.tar.bz2` },
    { text: 'tar', path: `${httpUrl}/archive.tar` },
  ];
  const defaultPropsData = {
    sshUrl,
    httpUrl,
    xcodeUrl,
    currentPath,
    directoryDownloadLinks,
  };

  const findCodeDropdownCloneItems = () => wrapper.findAllComponents(CodeDropdownCloneItem);
  const findCodeDropdownCloneItemAtIndex = (index) => findCodeDropdownCloneItems().at(index);

  const findCodeDropdownIdeGroup = () => wrapper.findComponent(CodeDropdownIdeGroup);
  const findCodeDropdownDownloadItems = () => wrapper.findAllComponents(CodeDropdownDownloadItem);
  const findCodeDropdownDownloadItemAtIndex = (index) => findCodeDropdownDownloadItems().at(index);

  const closeDropdown = jest.fn();

  const createComponent = (propsData = defaultPropsData) => {
    wrapper = shallowMount(CompactCodeDropdown, {
      propsData,
      stubs: {
        GlFormInputGroup,
        GlDisclosureDropdownGroup,
        GlDisclosureDropdown: stubComponent(GlDisclosureDropdown, {
          methods: {
            close: closeDropdown,
          },
        }),
      },
    });
  };

  describe('copyGroup', () => {
    describe('rendering', () => {
      it.each`
        name      | index | link
        ${'SSH'}  | ${0}  | ${sshUrl}
        ${'HTTP'} | ${1}  | ${httpUrl}
      `('renders correct link and a copy-button for $name', ({ index, link }) => {
        createComponent();

        const item = findCodeDropdownCloneItemAtIndex(index);
        expect(item.props('link')).toBe(link);
      });

      it.each`
        name         | value
        ${'sshUrl'}  | ${sshUrl}
        ${'httpUrl'} | ${httpUrl}
      `('does not fail if only $name is set', ({ name, value }) => {
        createComponent({ [name]: value });

        expect(findCodeDropdownCloneItemAtIndex(0).props('link')).toBe(value);
      });
    });

    describe('functionality', () => {
      it.each`
        name         | value
        ${'sshUrl'}  | ${null}
        ${'httpUrl'} | ${null}
      `('allows null values for the props', ({ name, value }) => {
        createComponent({ ...defaultPropsData, [name]: value });

        expect(findCodeDropdownCloneItems().length).toBe(1);
      });

      it('correctly calculates httpLabel for HTTPS protocol', () => {
        createComponent({ httpUrl: httpsUrl });

        expect(findCodeDropdownCloneItemAtIndex(0).attributes('label')).toContain('HTTPS');
      });

      it.each`
        name      | index | link
        ${'SSH'}  | ${0}  | ${sshUrl}
        ${'HTTP'} | ${1}  | ${httpUrl}
      `('does not close dropdown on $name item click', ({ index }) => {
        createComponent();

        findCodeDropdownCloneItemAtIndex(index).vm.$emit('action');

        expect(closeDropdown).not.toHaveBeenCalled();
      });
    });
  });

  describe('ideGroup', () => {
    const ideItems = [
      {
        extraAttrs: {
          download: '',
          rel: 'nofollow',
        },
        href: 'http://foo.bar/archive.zip',
        text: 'zip',
      },
      {
        extraAttrs: {
          download: '',
          rel: 'nofollow',
        },
        href: 'http://foo.bar/archive.tar.gz',
        text: 'tar.gz',
      },
      {
        extraAttrs: {
          download: '',
          rel: 'nofollow',
        },
        href: 'http://foo.bar/archive.tar.bz2',
        text: 'tar.bz2',
      },
      {
        extraAttrs: {
          download: '',
          rel: 'nofollow',
        },
        href: 'http://foo.bar/archive.tar',
        text: 'tar',
      },
    ];

    it('renders with correct props', () => {
      createComponent();
      expect(findCodeDropdownIdeGroup().exists()).toBe(true);

      const item = findCodeDropdownDownloadItemAtIndex(0);
      expect(item.props('items')).toStrictEqual(ideItems);
    });
  });

  describe('sourceCodeGroup', () => {
    beforeEach(() => {
      createComponent();
    });

    const sourceCodeItems = [
      {
        extraAttrs: {
          download: '',
          rel: 'nofollow',
        },
        href: 'http://foo.bar/archive.zip',
        text: 'zip',
      },
      {
        extraAttrs: {
          download: '',
          rel: 'nofollow',
        },
        href: 'http://foo.bar/archive.tar.gz',
        text: 'tar.gz',
      },
      {
        extraAttrs: {
          download: '',
          rel: 'nofollow',
        },
        href: 'http://foo.bar/archive.tar.bz2',
        text: 'tar.bz2',
      },
      {
        extraAttrs: {
          download: '',
          rel: 'nofollow',
        },
        href: 'http://foo.bar/archive.tar',
        text: 'tar',
      },
    ];

    it('renders with correct props', () => {
      expect(findCodeDropdownDownloadItems().length).toBe(1);

      const item = findCodeDropdownDownloadItemAtIndex(0);
      expect(item.props('items')).toStrictEqual(sourceCodeItems);
    });
  });

  describe('directoryDownloadLinksGroup', () => {
    beforeEach(() => {
      createComponent({ ...defaultPropsData, currentPath: '/subdir' });
    });

    const directoryDownloadItems = [
      {
        extraAttrs: {
          download: '',
          rel: 'nofollow',
        },
        href: 'http://foo.bar/archive.zip?path=/subdir',
        text: 'zip',
      },
      {
        extraAttrs: {
          download: '',
          rel: 'nofollow',
        },
        href: 'http://foo.bar/archive.tar.gz?path=/subdir',
        text: 'tar.gz',
      },
      {
        extraAttrs: {
          download: '',
          rel: 'nofollow',
        },
        href: 'http://foo.bar/archive.tar.bz2?path=/subdir',
        text: 'tar.bz2',
      },
      {
        extraAttrs: {
          download: '',
          rel: 'nofollow',
        },
        href: 'http://foo.bar/archive.tar?path=/subdir',
        text: 'tar',
      },
    ];

    it('renders with correct props', () => {
      expect(findCodeDropdownDownloadItems().length).toBe(2);

      const item = findCodeDropdownDownloadItemAtIndex(1);
      expect(item.props('items')).toStrictEqual(directoryDownloadItems);
    });
  });
});
