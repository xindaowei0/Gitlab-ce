import { GlDisclosureDropdown, GlDisclosureDropdownGroup } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import DownloadDropdown from '~/vue_shared/components/download_dropdown/download_dropdown.vue';

describe('Download Dropdown', () => {
  let wrapper;
  const httpUrl = 'http://foo.bar';
  const downloadLinks = [
    { text: 'zip', path: `${httpUrl}/archive.zip` },
    { text: 'tar.gz', path: `${httpUrl}/archive.tar.gz` },
    { text: 'tar.bz2', path: `${httpUrl}/archive.tar.bz2` },
    { text: 'tar', path: `${httpUrl}/archive.tar` },
  ];
  const sourceCodeGroupData = {
    name: 'Download source code',
    items: [
      {
        extraAttrs: { download: '', rel: 'nofollow' },
        text: 'zip',
        href: `${httpUrl}/archive.zip`,
      },
      {
        extraAttrs: { download: '', rel: 'nofollow' },
        text: 'tar.gz',
        href: `${httpUrl}/archive.tar.gz`,
      },
      {
        extraAttrs: { download: '', rel: 'nofollow' },
        text: 'tar.bz2',
        href: `${httpUrl}/archive.tar.bz2`,
      },
      {
        extraAttrs: { download: '', rel: 'nofollow' },
        text: 'tar',
        href: `${httpUrl}/archive.tar`,
      },
    ],
  };
  const artifactsGroupData = {
    name: 'Download artifacts',
    items: [
      {
        extraAttrs: { download: '', rel: 'nofollow' },
        text: 'zip',
        href: `${httpUrl}/archive.zip`,
      },
      {
        extraAttrs: { download: '', rel: 'nofollow' },
        text: 'tar.gz',
        href: `${httpUrl}/archive.tar.gz`,
      },
      {
        extraAttrs: { download: '', rel: 'nofollow' },
        text: 'tar.bz2',
        href: `${httpUrl}/archive.tar.bz2`,
      },
      {
        extraAttrs: { download: '', rel: 'nofollow' },
        text: 'tar',
        href: `${httpUrl}/archive.tar`,
      },
    ],
  };
  const defaultPropsData = {
    downloadLinks,
  };

  // const findGlDisclosureDropdown = () => wrapper.findComponent(GlDisclosureDropdown);
  const findSourceCodeGroup = () => wrapper.findByTestId('source-code-group');
  const findArtifactsGroup = () => wrapper.findByTestId('artifacts-group');

  // const closeDropdown = jest.fn();

  const createComponent = (propsData = defaultPropsData) => {
    wrapper = shallowMountExtended(DownloadDropdown, {
      propsData,
      stubs: {
        GlDisclosureDropdown,
        GlDisclosureDropdownGroup,
      },
    });
  };

  describe('Download links', () => {
    it('does not render download links if not set', () => {
      createComponent({ downloadLinks: [] });

      expect(findSourceCodeGroup().exists()).toBe(false);
    });

    it('renders download links if set', () => {
      createComponent();

      expect(findSourceCodeGroup().exists()).toBe(true);
    });

    it('renders with correct items', () => {
      createComponent();

      expect(findSourceCodeGroup().props('group')).toEqual(sourceCodeGroupData);
    });
  });

  describe('Artifacts', () => {
    it('does not render download links if not set', () => {
      createComponent();

      expect(findArtifactsGroup().exists()).toBe(false);
    });

    it('renders download links if set', () => {
      createComponent({ downloadArtifacts: downloadLinks });

      expect(findArtifactsGroup().exists()).toBe(true);
    });

    it('renders with correct items', () => {
      createComponent({ downloadArtifacts: downloadLinks });

      expect(findArtifactsGroup().props('group')).toEqual(artifactsGroupData);
    });
  });
});
