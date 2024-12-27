import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import DeploymentStatusLink from '~/environments/components/deployment_status_link.vue';
import EnvironmentDeploymentStatus from '~/environments/components/environment_deployment_status.vue';
import { resolvedEnvironment } from './graphql/mock_data';

describe('~/environments/components/environment_deployment_status.vue', () => {
  let deployment;
  let wrapper;

  beforeEach(() => {
    deployment = resolvedEnvironment.lastDeployment;
  });

  const createWrapper = ({ propsData = {} } = {}) => {
    return shallowMountExtended(EnvironmentDeploymentStatus, {
      propsData: {
        deployment,
        ...propsData,
      },
    });
  };

  const findStatusLink = () => wrapper.findComponent(DeploymentStatusLink);
  const findLatestBadge = () => wrapper.findByText('Latest Deployed');
  const findApprovalBadge = () => wrapper.findByText('Needs Approval');

  describe('status', () => {
    it('should pass the deployable status to the link', () => {
      wrapper = createWrapper();
      expect(findStatusLink().props()).toEqual({
        status: deployment.status,
        deploymentJob: deployment.deployable,
        deployment,
      });
    });
  });

  describe('latest', () => {
    it('should show a badge if the deployment is latest', () => {
      wrapper = createWrapper({ propsData: { latest: true } });

      expect(findLatestBadge().exists()).toBe(true);
    });

    it('should not show a badge if the deployment is not latest', () => {
      wrapper = createWrapper();

      expect(findLatestBadge().exists()).toBe(false);
    });
  });

  describe('approval badge', () => {
    it('should show a badge if the deployment needs approval', () => {
      wrapper = createWrapper({
        propsData: { deployment: { ...deployment, pendingApprovalCount: 5 } },
      });

      expect(findApprovalBadge().exists()).toBe(true);
    });

    it('should not show a badge if the deployment does not need approval', () => {
      wrapper = createWrapper();

      expect(findApprovalBadge().exists()).toBe(false);
    });
  });
});
