import { GlIcon, GlLink } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import Deployment from '~/environments/components/deployment.vue';
import Commit from '~/environments/components/commit.vue';
import { resolvedEnvironment } from './graphql/mock_data';

describe('~/environments/components/deployment.vue', () => {
  let deployment;
  let wrapper;

  beforeEach(() => {
    deployment = resolvedEnvironment.lastDeployment;
  });

  const createWrapper = ({ propsData = {} } = {}) => {
    return shallowMountExtended(Deployment, {
      propsData: {
        deployment,
        ...propsData,
      },
    });
  };

  const findCommit = () => wrapper.findComponent(Commit);
  const findShortSha = () => wrapper.findByTestId('deployment-commit-sha');
  const findShortShaLink = () => findShortSha().findComponent(GlLink);
  const findShortShaIcon = () => findShortSha().findComponent(GlIcon);
  const findTag = () => wrapper.findByTestId('deployment-tag');
  const findTagLink = () => findTag().findComponent(GlLink);
  const findTagIcon = () => findTag().findComponent(GlIcon);
  const findTimestamp = () => wrapper.findByTestId('deployment-timestamp');
  const findTimestampIcon = () => findTimestamp().findComponent(GlIcon);

  describe('commit message', () => {
    describe('with commit', () => {
      beforeEach(() => {
        wrapper = createWrapper();
      });

      it('shows the commit component', () => {
        expect(findCommit().props('commit')).toBe(deployment.commit);
      });
    });

    describe('without a commit', () => {
      it('displays nothing', () => {
        const noCommit = {
          ...deployment,
          commit: null,
        };
        wrapper = createWrapper({ propsData: { deployment: noCommit } });

        expect(findCommit().exists()).toBe(false);
      });
    });
  });

  describe('shortSha', () => {
    describe('is present', () => {
      beforeEach(() => {
        wrapper = createWrapper();
      });

      it('shows the short SHA for the commit of the deployment', () => {
        expect(findShortShaLink().text()).toBe(deployment.commit.shortId);
        expect(findShortShaLink().attributes('href')).toBe(deployment.commit.commitPath);
      });

      it('shows the commit icon', () => {
        expect(findShortShaIcon().props('name')).toBe('commit');
      });
    });

    describe('is not present', () => {
      it('does not show the short SHA for the commit of the deployment', () => {
        wrapper = createWrapper({
          propsData: {
            deployment: {
              ...deployment,
              commit: null,
            },
          },
        });
        expect(findShortSha().exists()).toBe(false);
      });
    });
  });

  describe('tag', () => {
    describe('is present', () => {
      const ref = {
        name: 'v1.0.0',
        refPath: '/tags/v1.0.0',
      };
      beforeEach(() => {
        const deploymentWithTag = {
          ...deployment,
          tag: true,
          ref,
        };
        wrapper = createWrapper({
          propsData: {
            deployment: deploymentWithTag,
          },
        });
      });

      it('shows tag information', () => {
        expect(findTagLink().text()).toBe(ref.name);
        expect(findTagLink().attributes('href')).toBe(ref.refPath);
      });

      it('displays the tag icon', () => {
        expect(findTagIcon().props('name')).toBe('tag');
      });
    });

    describe('is not present', () => {
      it('does not show the tag', () => {
        wrapper = createWrapper();
        expect(findTag().exists()).toBe(false);
      });
    });
  });

  describe('created at time', () => {
    it('displays the calendar icon', () => {
      wrapper = createWrapper();
      expect(findTimestampIcon().props('name')).toBe('calendar');
    });

    it('shows the timestamp the deployment was created at if deployedAt is null', () => {
      wrapper = createWrapper({
        propsData: { deployment: { ...deployment, deployedAt: null } },
      });
      expect(findTimestamp().text()).toBe('January 7, 2022 at 3:46:27 PM GMT');
    });

    it('shows the timestamp the deployment was deployed at if deployedAt is present', () => {
      wrapper = createWrapper();
      expect(findTimestamp().text()).toBe('January 7, 2022 at 3:47:32 PM GMT');
    });

    describe('is not present', () => {
      it('does not show the timestamp', () => {
        wrapper = createWrapper({
          propsData: { deployment: { ...deployment, createdAt: null, deployedAt: null } },
        });

        expect(findTimestamp().exists()).toBe(false);
      });
    });
  });
});
